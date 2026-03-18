import sys
import random
import json
from pathlib import Path
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QObject, Signal, Slot, Property


def resource_path(filename=""):
    base = Path(sys._MEIPASS) if hasattr(sys, '_MEIPASS') else Path(__file__).parent
    return base / filename if filename else base


def file_url(relative):
    p = resource_path(relative)
    return "file:///" + p.as_posix() if p.exists() else ""


class AppEngine(QObject):

    winnerChanged  = Signal()
    nagradaChanged = Signal()
    nagradeChanged = Signal()
    historyChanged = Signal()
    resetDone      = Signal()
    errorOccurred  = Signal(str)  # za poruke o greskama

    def __init__(self):
        super().__init__()
        self._all_nagrade  = self._load_nagrade()
        self._all_ucesnici = self._load_ucesnici()
        # FIX 3: kesiramo listu sponzora jednom pri startu
        self._sponzori_files = self._scan_sponzori()
        self._reset()

    # ── Pomocne funkcije ─────────────────────────────────────────────

    def _scan_sponzori(self):
        folder = resource_path("assets/sponzori")
        if folder.exists():
            files = sorted(list(folder.glob("*.png")) + list(folder.glob("*.jpg")))
            return files
        return []

    def _reset(self):
        self._preostale            = list(range(len(self._all_nagrade)))
        self._dobitnici            = set()
        self._history              = []
        self._winner_ime           = ""
        self._winner_akred         = ""
        self._winner_idx           = -1
        self._nagrada_naziv        = ""
        self._nagrada_slika        = ""
        self._nagrada_sponzor      = ""
        self._nagrada_sponzor_logo = ""
        self._nagrada_idx          = -1
        # FIX 2: flag koji sprecava dvostruki confirmDraw
        self._draw_confirmed       = True  # True = nema aktivnog izvlacenja

    def _load_ucesnici(self):
        path = resource_path("ucesnici.txt")
        result = []
        if path.exists():
            for line in path.read_text(encoding="utf-8").splitlines():
                line = line.strip()
                if not line:
                    continue
                if "," in line:
                    parts = line.split(",", 1)
                    result.append({"ime": parts[0].strip(), "akred": parts[1].strip()})
                else:
                    result.append({"ime": line, "akred": "N/A"})
        return result or [{"ime": "Nema ucesnika", "akred": "0000"}]

    def _load_nagrade(self):
        path = resource_path("nagrade.json")
        if not path.exists():
            return []
        # FIX 7: hvatamo JSON greske
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            if not isinstance(data, list):
                print("GRESKA: nagrade.json mora biti lista!")
                return []
            return data
        except json.JSONDecodeError as e:
            print(f"GRESKA: nagrade.json nije validan JSON: {e}")
            return []

    # ── Properties ───────────────────────────────────────────────────

    @Property(str, notify=winnerChanged)
    def winnerIme(self): return self._winner_ime

    @Property(str, notify=winnerChanged)
    def winnerAkred(self): return self._winner_akred

    @Property(str, notify=nagradaChanged)
    def nagradaNaziv(self): return self._nagrada_naziv

    @Property(str, notify=nagradaChanged)
    def nagradaSlika(self): return file_url(self._nagrada_slika) if self._nagrada_slika else ""

    @Property(str, notify=nagradaChanged)
    def nagradaSponzor(self): return self._nagrada_sponzor

    @Property(str, notify=nagradaChanged)
    def nagradaSponzorLogo(self): return file_url(self._nagrada_sponzor_logo) if self._nagrada_sponzor_logo else ""

    @Property(int, notify=nagradeChanged)
    def preostaloNagrada(self): return len(self._preostale)

    @Property(int, notify=nagradeChanged)
    def ukupnoNagrada(self): return len(self._all_nagrade)

    @Property(bool, notify=nagradeChanged)
    def sveGotovo(self): return len(self._preostale) == 0

    @Property(int, notify=historyChanged)
    def historyCount(self): return len(self._history)

    @Property(str, constant=True)
    def umsLogoUrl(self): return file_url("assets/UMS_beli.png")

    # ── Getteri za trake ─────────────────────────────────────────────

    @Slot(int, result=str)
    def getUcesnik(self, index):
        if not self._all_ucesnici:
            return ""
        return self._all_ucesnici[index % len(self._all_ucesnici)]["ime"]

    @Slot(result=int)
    def countUcesnici(self):
        return max(len(self._all_ucesnici), 1)  # FIX 8: nikad ne vraca 0

    @Slot(int, result=str)
    def getNagrada(self, index):
        if not self._all_nagrade:
            return ""
        return self._all_nagrade[index % len(self._all_nagrade)].get("naziv", "")

    @Slot(result=int)
    def countNagrade(self):
        return max(len(self._all_nagrade), 1)  # FIX 8: nikad ne vraca 0

    @Slot(int, result=str)
    def getSponzor(self, index):
        # FIX 3: koristimo kesiranu listu
        if not self._sponzori_files:
            return ""
        return "file:///" + self._sponzori_files[index % len(self._sponzori_files)].as_posix()

    @Slot(result=int)
    def countSponzori(self):
        # FIX 3: koristimo kesiranu listu
        return len(self._sponzori_files)

    # ── istorija ────────────────────────────────────────────────────

    @Slot(int, result=str)
    def historyNagrada(self, i):
        if i < 0 or i >= len(self._history): return ""
        return self._history[i].get("nagrada", "")

    @Slot(int, result=str)
    def historySlika(self, i):
        if i < 0 or i >= len(self._history): return ""
        return file_url(self._history[i].get("slika", ""))

    @Slot(int, result=str)
    def historySponzor(self, i):
        if i < 0 or i >= len(self._history): return ""
        return self._history[i].get("sponzor", "")

    @Slot(int, result=str)
    def historySponzorLogo(self, i):
        if i < 0 or i >= len(self._history): return ""
        return file_url(self._history[i].get("sponzor_logo", ""))

    @Slot(int, result=str)
    def historyWinner(self, i):
        if i < 0 or i >= len(self._history): return ""
        return self._history[i].get("winner_ime", "")

    @Slot(int, result=str)
    def historyAkred(self, i):
        if i < 0 or i >= len(self._history): return ""
        return self._history[i].get("winner_akred", "")

    # ── Izvlacenje ───────────────────────────────────────────────────

    @Slot(result=int)
    def pickNagrada(self):
        # FIX 1: ako nema preostalih vrati -1, QML ce provjeriti
        if not self._preostale:
            return -1
        pos = random.randint(0, len(self._preostale) - 1)
        idx = self._preostale[pos]
        n = self._all_nagrade[idx]
        self._nagrada_idx          = idx
        self._nagrada_naziv        = n.get("naziv", "")
        self._nagrada_slika        = n.get("slika", "")
        self._nagrada_sponzor      = n.get("sponzor_naziv", "")
        self._nagrada_sponzor_logo = n.get("sponzor_logo", "")
        # FIX 2: novo izvlacenje = nije jos potvrdjeno
        self._draw_confirmed = False
        self.nagradaChanged.emit()
        return idx

    @Slot(result=int)
    def pickWinner(self):
        # FIX 5: ako su svi vec dobili, ne resetujemo automatski
        # nego biramo samo medjuonih koji nikad nisu dobili
        dostupni = [i for i in range(len(self._all_ucesnici)) if i not in self._dobitnici]
        if not dostupni:
            # svi su vec dobili nagradu — resetujemo samo ako je to jedina opcija
            self._dobitnici = set()
            dostupni = list(range(len(self._all_ucesnici)))
        idx = random.choice(dostupni)
        u = self._all_ucesnici[idx]
        self._winner_ime   = u["ime"]
        self._winner_akred = u["akred"]
        self._winner_idx   = idx
        self.winnerChanged.emit()
        return idx

    @Slot()
    def confirmDraw(self):
        # FIX 2: sprecavamo dvostruki poziv
        if self._draw_confirmed:
            return
        self._draw_confirmed = True

        if self._nagrada_idx in self._preostale:
            self._preostale.remove(self._nagrada_idx)
        if self._winner_idx >= 0:
            self._dobitnici.add(self._winner_idx)

        self._history.append({
            "nagrada":      self._nagrada_naziv,
            "slika":        self._nagrada_slika,
            "sponzor":      self._nagrada_sponzor,
            "sponzor_logo": self._nagrada_sponzor_logo,
            "winner_ime":   self._winner_ime,
            "winner_akred": self._winner_akred,
        })
        self.nagradeChanged.emit()
        self.historyChanged.emit()

    @Slot()
    def resetAll(self):
        self._reset()
        self.nagradeChanged.emit()
        self.winnerChanged.emit()
        self.nagradaChanged.emit()
        self.historyChanged.emit()
        self.resetDone.emit()


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("Izvlacenje Dobitnika")
    engine_obj = AppEngine()
    engine     = QQmlApplicationEngine()
    engine.rootContext().setContextProperty("appEngine", engine_obj)
    qml_path = resource_path("main.qml")
    engine.load(str(qml_path))
    if not engine.rootObjects():
        print("GRESKA: QML se nije ucitao!")
        sys.exit(1)
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
