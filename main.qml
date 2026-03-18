import QtQuick
import QtQuick.Controls
import QtMultimedia

ApplicationWindow {
    id: root
    visible: true
    width: 1440
    height: 900
    minimumWidth: 1300
    minimumHeight: 820
    title: "Izvlacenje Dobitnika"
    color: "#e1d2a9"

    readonly property int itemWidth:     Math.round(220 * layoutScale)
    property bool   spinning:           false
    property real   nagradaOffset:      0
    property real   winnerOffset:       0
    property string pickedNagrada:      ""
    property string pickedNagradaSlika: ""
    property string pickedSponzor:      ""
    property string pickedSponzorLogo:  ""
    property string pickedWinner:       ""
    property string pickedAkred:        ""
    property bool   showPopup:          false
    property bool   showSummary:        false
    property bool   showResetConfirm:   false
    property int    preostaloNagrada:   appEngine.preostaloNagrada
    property int    historyCount:       0
    property real   popupOpacity:       0
    property real   popupScale:         0.85

    SoundEffect {
        id: prizeSpinSound
        source: "assets/sounds/spin3.wav"
        volume: 1.0
    }

    SoundEffect {
        id: winnerSpinSound
        source: "assets/sounds/spin6.wav"
        volume: 1.0
    }

    SoundEffect {
        id: winSound
        source: "assets/sounds/win.wav"
        volume: 1.0
    }

    readonly property real layoutScale: Math.min(root.width / 1360, 2.5)
    readonly property real logoScale:   Math.min(root.width / 1440, 2.0)
    readonly property int  minSideWidth: 200
    readonly property int stripWidth: Math.min(Math.round(1080 * layoutScale), root.width - minSideWidth * 2)
    readonly property int sideWidth:  (root.width - stripWidth) / 2
    readonly property int sidePad:    18
    readonly property int innerPad:   14
    readonly property int usableW:    sideWidth - sidePad - innerPad
    readonly property int logoRows:   6
    readonly property int logoGap:    10
    readonly property int logoW:      Math.min(Math.floor((usableW - logoGap) / 2), Math.round(180 * logoScale))
    readonly property int logoH:      Math.min(Math.floor(logoW * 0.62), Math.floor((mainArea.height - logoRows * logoGap) / logoRows))

    onShowPopupChanged: {
        if (showPopup) {
            popupOpacity = 0
            popupScale   = 0.82
            popupInAnim.start()
            popupScaleAnim.start()
            confettiCanvas.startConfetti()
        }
    }

    onSpinningChanged: {
        if (!spinning) {
            prizeSpinSound.stop()
            winnerSpinSound.stop()
        }
    }

    Connections {
        target: appEngine
        function onResetDone() {
            root.nagradaOffset    = 0
            root.winnerOffset     = 0
            root.pickedNagrada    = ""
            root.pickedWinner     = ""
            root.pickedAkred      = ""
            root.preostaloNagrada = appEngine.preostaloNagrada
            root.historyCount     = 0
            root.showSummary      = false
        }
        function onHistoryChanged() {
            root.historyCount = appEngine.historyCount
        }
    }

    // ── Naslov ────────────────────────────────────────────────────────
    Column {
        id: titleArea
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20
        spacing: 4
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\u2605  Dentalna Lutrija  \u2605"
            color: "#8B6914"; font.pixelSize: 14; font.letterSpacing: 7; opacity: 0.9
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Izvla\u010denje Dobitnika"
            color: "#2C1A00"; font.pixelSize: 52; font.family: "Georgia"; font.letterSpacing: 2
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Preostalo nagrada: " + root.preostaloNagrada + " / " + appEngine.ukupnoNagrada
            color: "#8B6914"; font.pixelSize: 20; font.letterSpacing: 2; opacity: 0.8
        }
    }

    // ── Glavni layout ─────────────────────────────────────────────────
    Item {
        id: mainArea
        anchors.top: titleArea.bottom; anchors.topMargin: Math.round(-220 * root.layoutScale)
        anchors.left: parent.left; anchors.right: parent.right
        anchors.bottom: bottomBar.top

        // ── SPONZORI LIJEVO ───────────────────────────────────────────
        Item {
            anchors.left: parent.left; anchors.leftMargin: root.sidePad
            anchors.top: parent.top; anchors.bottom: parent.bottom
            width: root.usableW
            Column {
                anchors.centerIn: parent
                spacing: root.logoGap
                Repeater {
                    model: root.logoRows
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: root.logoGap
                        Rectangle {
                            property int sIdx: index * 2
                            width: root.logoW; height: root.logoH
                            color: "transparent"; radius: 0; border.width: 0
                            visible: sIdx < Math.min(11, appEngine.countSponzori())
                            Image { anchors.fill:parent; source: parent.visible ? appEngine.getSponzor(parent.sIdx) : ""; fillMode:Image.PreserveAspectFit; smooth:true; mipmap:true; sourceSize.width: root.logoW*2; sourceSize.height: root.logoH*2 }
                        }
                        Rectangle {
                            property int sIdx: index * 2 + 1
                            width: root.logoW; height: root.logoH
                            color: "transparent"; radius: 0; border.width: 0
                            visible: sIdx < Math.min(11, appEngine.countSponzori())
                            Image { anchors.fill:parent; source: parent.visible ? appEngine.getSponzor(parent.sIdx) : ""; fillMode:Image.PreserveAspectFit; smooth:true; mipmap:true; sourceSize.width: root.logoW*2; sourceSize.height: root.logoH*2 }
                        }
                    }
                }
            }
        }

        // ── SPONZORI DESNO ────────────────────────────────────────────
        Item {
            anchors.right: parent.right; anchors.rightMargin: root.sidePad
            anchors.top: parent.top; anchors.bottom: parent.bottom
            width: root.usableW
            Column {
                anchors.centerIn: parent
                spacing: root.logoGap
                Repeater {
                    model: root.logoRows
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: root.logoGap
                        Rectangle {
                            property int sIdx: 11 + index * 2
                            width: root.logoW; height: root.logoH
                            color: "transparent"; radius: 0; border.width: 0
                            visible: sIdx < appEngine.countSponzori()
                            Image { anchors.fill:parent; source: parent.visible ? appEngine.getSponzor(parent.sIdx) : ""; fillMode:Image.PreserveAspectFit; smooth:true; mipmap:true; sourceSize.width: root.logoW*2; sourceSize.height: root.logoH*2 }
                        }
                        Rectangle {
                            property int sIdx: 11 + index * 2 + 1
                            width: root.logoW; height: root.logoH
                            color: "transparent"; radius: 0; border.width: 0
                            visible: sIdx < appEngine.countSponzori()
                            Image { anchors.fill:parent; source: parent.visible ? appEngine.getSponzor(parent.sIdx) : ""; fillMode:Image.PreserveAspectFit; smooth:true; mipmap:true; sourceSize.width: root.logoW*2; sourceSize.height: root.logoH*2 }
                        }
                    }
                }
            }
        }

        // ── CENTAR ────────────────────────────────────────────────────
        Column {
            anchors.centerIn: parent
            width: root.stripWidth
            spacing: 10

            // Spacer — UMS logo u sredini između naslova i prve trake
            Item { width: 20; height: 20 }

            // UMS logo
            Image {
                anchors.horizontalCenter: parent.horizontalCenter;
                source: appEngine.umsLogoUrl
                width: Math.round(root.stripWidth * 0.25)
                height: Math.round(root.stripWidth * 0.10)
                fillMode: Image.PreserveAspectFit
                smooth: true; mipmap: true
                sourceSize.width: 680; sourceSize.height: 200
            }

            // Traka nagrada
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Text { anchors.horizontalCenter:parent.horizontalCenter; text:"N A G R A D A"; color:"#8B6914"; font.pixelSize:Math.round(25 * root.layoutScale); font.letterSpacing:6; opacity:0.7 }
                Item {
                    id: nagradaStrip; width: root.stripWidth; height: Math.round(176 * root.layoutScale)
                    anchors.horizontalCenter: parent.horizontalCenter
                    readonly property real loopOffset: root.nagradaOffset % (appEngine.countNagrade() * root.itemWidth)
                    Rectangle{width:parent.width;height:28;color:"#2C1A00";border.color:"#8B6914";border.width:2;radius:4;anchors.top:parent.top
                        Row{anchors.centerIn:parent;spacing:7;Repeater{model:28;Rectangle{width:18;height:14;radius:2;color:"#e1d2a9";border.color:"#8B6914";border.width:1}}}}
                    Rectangle{
                        width:parent.width;height:Math.round(120 * root.layoutScale);color:"#2C1A00";border.color:"#8B6914";border.width:2;anchors.top:parent.top;anchors.topMargin:Math.round(28 * root.layoutScale);clip:true
                        Repeater{model:9
                            Rectangle{
                                property int slot:index-4
                                property int pIdx:{var c=Math.floor(nagradaStrip.loopOffset/root.itemWidth);var i=(c+slot)%appEngine.countNagrade();return i<0?i+appEngine.countNagrade():i}
                                property real slotX:{var c=nagradaStrip.loopOffset/root.itemWidth;var f=(c-Math.floor(c))*root.itemWidth;return (parent.width-root.itemWidth)/2-f+slot*root.itemWidth}
                                x:slotX;y:0;width:root.itemWidth;height:Math.round(120 * root.layoutScale);color:"transparent";border.color:"#3D2800";border.width:1
                                Text{anchors.centerIn:parent;width:parent.width-20;text:appEngine.getNagrada(pIdx);color:"#e1d2a9";font.pixelSize:28;font.family:"Georgia";horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap}
                            }}
                        Rectangle{anchors.left:parent.left;anchors.top:parent.top;anchors.bottom:parent.bottom;width:parent.width*0.15;z:2;gradient:Gradient{orientation:Gradient.Horizontal;GradientStop{position:0.0;color:"#2C1A00"}GradientStop{position:1.0;color:"transparent"}}}
                        Rectangle{anchors.right:parent.right;anchors.top:parent.top;anchors.bottom:parent.bottom;width:parent.width*0.15;z:2;gradient:Gradient{orientation:Gradient.Horizontal;GradientStop{position:0.0;color:"transparent"}GradientStop{position:1.0;color:"#2C1A00"}}}
                        Rectangle{anchors.centerIn:parent;width:root.itemWidth;height:parent.height;color:"transparent";border.color:root.spinning?"#55c9a84c":"#aac9a84c";border.width:2;z:3;Behavior on border.color{ColorAnimation{duration:500}}}
                    }
                    Rectangle{width:parent.width;height:Math.round(28 * root.layoutScale);color:"#2C1A00";border.color:"#8B6914";border.width:2;radius:4;anchors.top:parent.top;anchors.topMargin:Math.round(148 * root.layoutScale)
                        Row{anchors.centerIn:parent;spacing:7;Repeater{model:28;Rectangle{width:18;height:14;radius:2;color:"#e1d2a9";border.color:"#8B6914";border.width:1}}}}
                }
            }

            // Traka ucesnika
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Text{anchors.horizontalCenter:parent.horizontalCenter;text:"U \u010c E S N I K";color:"#8B6914";font.pixelSize:Math.round(25 * root.layoutScale);font.letterSpacing:6;opacity:0.7}
                Item {
                    id: winnerStrip; width: root.stripWidth; height: Math.round(176 * root.layoutScale)
                    anchors.horizontalCenter: parent.horizontalCenter
                    readonly property real loopOffset: root.winnerOffset % (appEngine.countUcesnici() * root.itemWidth)
                    Rectangle{width:parent.width;height: Math.round(28 * root.layoutScale);color:"#2C1A00";border.color:"#8B6914";border.width:2;radius:4;anchors.top:parent.top
                        Row{anchors.centerIn:parent;spacing:7;Repeater{model:28;Rectangle{width:18;height:14;radius:2;color:"#e1d2a9";border.color:"#8B6914";border.width:1}}}}
                    Rectangle{
                        width:parent.width;height: Math.round(120 * root.layoutScale);color:"#2C1A00";border.color:"#8B6914";border.width:2;anchors.top:parent.top;anchors.topMargin: Math.round(28 * root.layoutScale);clip:true
                        Repeater{model:9
                            Rectangle{
                                property int slot:index-4
                                property int pIdx:{var c=Math.floor(winnerStrip.loopOffset/root.itemWidth);var i=(c+slot)%appEngine.countUcesnici();return i<0?i+appEngine.countUcesnici():i}
                                property real slotX:{var c=winnerStrip.loopOffset/root.itemWidth;var f=(c-Math.floor(c))*root.itemWidth;return (parent.width-root.itemWidth)/2-f+slot*root.itemWidth}
                                x:slotX;y:0;width:root.itemWidth;height:Math.round(120 * root.layoutScale);color:"transparent";border.color:"#3D2800";border.width:1
                                Text{anchors.centerIn:parent;width:parent.width-20;text:appEngine.getUcesnik(pIdx);color:"#e1d2a9";font.pixelSize:28;font.family:"Georgia";horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap}
                            }}
                        Rectangle{anchors.left:parent.left;anchors.top:parent.top;anchors.bottom:parent.bottom;width:parent.width*0.15;z:2;gradient:Gradient{orientation:Gradient.Horizontal;GradientStop{position:0.0;color:"#2C1A00"}GradientStop{position:1.0;color:"transparent"}}}
                        Rectangle{anchors.right:parent.right;anchors.top:parent.top;anchors.bottom:parent.bottom;width:parent.width*0.15;z:2;gradient:Gradient{orientation:Gradient.Horizontal;GradientStop{position:0.0;color:"transparent"}GradientStop{position:1.0;color:"#2C1A00"}}}
                        Rectangle{anchors.centerIn:parent;width:root.itemWidth;height:parent.height;color:"transparent";border.color:root.spinning?"#55c9a84c":"#aac9a84c";border.width:2;z:3;Behavior on border.color{ColorAnimation{duration:500}}}
                    }
                    Rectangle{width:parent.width;height:Math.round(28 * root.layoutScale);color:"#2C1A00";border.color:"#8B6914";border.width:2;radius:4;anchors.top:parent.top;anchors.topMargin:Math.round(148 * root.layoutScale)
                        Row{anchors.centerIn:parent;spacing:7;Repeater{model:28;Rectangle{width:18;height:14;radius:2;color:"#e1d2a9";border.color:"#8B6914";border.width:1}}}}
                }
            }

            // Dugmad
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16
                Rectangle {
                    width:Math.round(260 * root.layoutScale);height:Math.round(48 * root.layoutScale);radius:2
                    color:root.spinning?"transparent":"#2C1A00"
                    border.color:root.spinning?"#8B6914":"transparent";border.width:root.spinning?2:0
                    Behavior on color{ColorAnimation{duration:300}}
                    Text{anchors.centerIn:parent;text:root.spinning?"Vrti se...":(root.preostaloNagrada===0?"Nema vise nagrada":"\uD83C\uDFAC  Izvuci Dobitnika");color:root.spinning?"#8B6914":"#e1d2a9";font.pixelSize:Math.round(13 * root.layoutScale);font.family:"Georgia";font.bold:true;font.letterSpacing:3}
                    MouseArea{anchors.fill:parent;enabled:!root.spinning&&root.preostaloNagrada>0;cursorShape:(!root.spinning&&root.preostaloNagrada>0)?Qt.PointingHandCursor:Qt.ArrowCursor;onClicked:startDraw()}
                }
                Rectangle {
                    width:Math.round(180 * root.layoutScale);height:Math.round(48 * root.layoutScale);radius:2;color:"transparent"
                    border.color:"#8B6914";border.width:2
                    opacity: root.historyCount > 0 ? 1.0 : 0.35
                    Text{anchors.centerIn:parent;text:"\uD83D\uDCCB  Rezultati";color:"#8B6914";font.pixelSize:12;font.family:"Georgia";font.bold:true;font.letterSpacing:1}
                    MouseArea{
                        anchors.fill:parent
                        enabled: root.historyCount > 0
                        cursorShape: root.historyCount > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.showSummary = true
                    }
                }
                Rectangle {
                    width:Math.round(140 * root.layoutScale);height:Math.round(48 * root.layoutScale);radius:2;color:"transparent";border.color:"#8B6914";border.width:2
                    Text{anchors.centerIn:parent;text:"\u21BA  Reset";color:"#8B6914";font.pixelSize:13;font.family:"Georgia";font.bold:true;font.letterSpacing:2}
                    MouseArea{anchors.fill:parent;enabled:!root.spinning;cursorShape:Qt.PointingHandCursor;onClicked:root.showResetConfirm=true}
                }
            }
        }
    }

    Rectangle {
        id: bottomBar
        anchors.left:parent.left;anchors.right:parent.right;anchors.bottom:parent.bottom
        height:6;color:"#2C1A00"
    }

    // ═══════════════════════════════════════════════════════════════
    // POPUP DOBITNIKA
    // ═══════════════════════════════════════════════════════════════
    Item {
        anchors.fill: parent
        visible: root.showPopup
        z: 100

        Rectangle { anchors.fill:parent; color:"#000000"; opacity:root.popupOpacity * 0.72 }

        // Konfete
        Canvas {
            id: confettiCanvas
            anchors.fill: parent; z: 1
            property var particles: []
            property bool active: false
            property var cols: ["#FFD700","#FF6B6B","#4ECDC4","#45B7D1","#96CEB4","#FFEAA7","#DDA0DD","#F7DC6F","#BB8FCE","#FF9F43","#EE5A24","#0652DD"]
            function startConfetti() {
                var arr = []
                for (var i = 0; i < 120; i++) {
                    arr.push({ x:Math.random()*width, y:-10-Math.random()*300, vx:(Math.random()-0.5)*3.5, vy:1.5+Math.random()*3.5, w:6+Math.random()*10, h:4+Math.random()*6, rot:Math.random()*360, vrot:(Math.random()-0.5)*6, col:cols[Math.floor(Math.random()*cols.length)], type:Math.random()>0.4?0:1, life:1.0, wobT:Math.random()*6.28, wobS:0.04+Math.random()*0.04 })
                }
                particles = arr; active = true; confTimer.start()
            }
            function stopConfetti() { active=false; confTimer.stop(); particles=[]; requestPaint() }
            onPaint: {
                var ctx=getContext("2d"); ctx.clearRect(0,0,width,height)
                if (!active||particles.length===0) return
                for (var i=0;i<particles.length;i++) { var p=particles[i]; if(p.life<=0) continue; ctx.save(); ctx.globalAlpha=p.life; ctx.fillStyle=p.col; ctx.translate(p.x,p.y); ctx.rotate(p.rot*Math.PI/180); if(p.type===0){ctx.fillRect(-p.w/2,-p.h/2,p.w,p.h)}else{ctx.beginPath();ctx.arc(0,0,p.w/2,0,6.2832);ctx.fill()} ctx.restore() }
            }
            Timer {
                id: confTimer; interval:16; repeat:true
                onTriggered: {
                    if (!confettiCanvas.active) return
                    var ps=confettiCanvas.particles, any=false
                    for (var i=0;i<ps.length;i++) { var p=ps[i]; p.wobT+=p.wobS; p.x+=p.vx+Math.sin(p.wobT)*1.2; p.y+=p.vy; p.vy+=0.06; p.rot+=p.vrot; if(p.y>confettiCanvas.height*0.65) p.life-=0.018; if(p.life>0&&p.y<confettiCanvas.height+20) any=true }
                    confettiCanvas.requestPaint(); if (!any) confettiCanvas.stopConfetti()
                }
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(Math.round(900 * root.layoutScale), root.width - 80)
            height: Math.min(Math.round(640 * root.layoutScale), root.height - 60)
            color: "#f5f0e8"; radius: 12
            border.color: "#c9a84c"; border.width: 2
            z: 2; opacity: root.popupOpacity; scale: root.popupScale

            Rectangle{anchors.top:parent.top;anchors.left:parent.left;anchors.right:parent.right;height:6;color:"#c9a84c";radius:12}

            Row {
                anchors.fill: parent; anchors.margins: 36; anchors.topMargin: 46; spacing: 32

                // Lijevo — nagrada + sponzor
                Column {
                    width: 390; height: parent.height; spacing: 0

                    Text { anchors.horizontalCenter:parent.horizontalCenter; text:"N A G R A D A"; color:"#8B6914"; font.pixelSize:11; font.letterSpacing:5; opacity:0.7 }
                    Item { width:1; height:10 }

                    // Slika nagrade — BEZ pozadine
                    Image {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 340; height: 230
                        source: root.pickedNagradaSlika
                        fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                        sourceSize.width: 680; sourceSize.height: 460
                        // Fallback ako nema slike
                        Text { anchors.centerIn:parent; visible:parent.source===""; text:"\uD83C\uDFC6"; font.pixelSize:64 }
                    }

                    Item { width:1; height:12 }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.pickedNagrada
                        color: "#2C1A00"; font.pixelSize:22; font.family:"Georgia"; font.bold:true
                        horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; width: 360
                    }
                    Item { width:1; height:14 }

                    Rectangle { anchors.horizontalCenter:parent.horizontalCenter; width:320; height:1; color:"#c9a84c"; opacity:0.4 }
                    Item { width:1; height:14 }

                    // Sponzor
                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 8
                        Text { anchors.horizontalCenter:parent.horizontalCenter; text:"D O N I R A O"; color:"#8B6914"; font.pixelSize:10; font.letterSpacing:4; opacity:0.7 }
                        // Logo sponzora — BEZ pozadine
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 200; height: 80
                            source: root.pickedSponzorLogo
                            fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                            sourceSize.width: 400; sourceSize.height: 160
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.pickedSponzor
                            color: "#2C1A00"; font.pixelSize:18; font.family:"Georgia"; font.bold:true
                            horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; width: 360
                        }
                    }
                }

                // Separator
                Rectangle { width:1; height:parent.height*0.88; anchors.verticalCenter:parent.verticalCenter; color:"#c9a84c"; opacity:0.35 }

                // Desno — dobitnik
                Column {
                    width: 330; anchors.verticalCenter: parent.verticalCenter; spacing: 22
                    Text{anchors.horizontalCenter:parent.horizontalCenter;text:"D O B I T N I K";color:"#8B6914";font.pixelSize:11;font.letterSpacing:5;opacity:0.7}
                    Text{anchors.horizontalCenter:parent.horizontalCenter;text:"\uD83C\uDF89";font.pixelSize:52}
                    Text{anchors.horizontalCenter:parent.horizontalCenter;text:root.pickedWinner;color:"#2C1A00";font.pixelSize:30;font.family:"Georgia";font.bold:true;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;width:310}
                    Rectangle{anchors.horizontalCenter:parent.horizontalCenter;width:220;height:80;color:"#2C1A00";radius:10;border.color:"#c9a84c";border.width:2
                        Column{anchors.centerIn:parent;spacing:5
                            Text{anchors.horizontalCenter:parent.horizontalCenter;text:"A K R E D I T A C I J A";color:"#c9a84c";font.pixelSize:9;font.letterSpacing:3;opacity:0.85}
                            Text{anchors.horizontalCenter:parent.horizontalCenter;text:"#"+root.pickedAkred;color:"#e1d2a9";font.pixelSize:34;font.family:"Georgia";font.bold:true;font.letterSpacing:2}
                        }}
                    Rectangle{anchors.horizontalCenter:parent.horizontalCenter;width:220;height:52;radius:4;color:"#c9a84c"
                        Text{anchors.centerIn:parent;text:"Zatvori";color:"#1a1200";font.pixelSize:15;font.family:"Georgia";font.bold:true;font.letterSpacing:3}
                        MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor
                            onClicked:{
                                confettiCanvas.stopConfetti()
                                appEngine.confirmDraw()
                                root.preostaloNagrada = appEngine.preostaloNagrada
                                root.showPopup = false
                                if (appEngine.sveGotovo) root.showSummary = true
                            }}}
                }
            }
        }
    }

    NumberAnimation{id:popupInAnim;target:root;property:"popupOpacity";from:0;to:1;duration:420;easing.type:Easing.OutCubic}
    NumberAnimation{id:popupScaleAnim;target:root;property:"popupScale";from:0.82;to:1.0;duration:460;easing.type:Easing.OutBack;easing.overshoot:1.1}

    // ═══════════════════════════════════════════════════════════════
    // SUMMARY POPUP — svi dobitnici
    // ═══════════════════════════════════════════════════════════════
    Rectangle {
        anchors.fill: parent
        color: "#CC000000"
        visible: root.showSummary
        z: 120

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(root.width - 80, 1200)
            height: Math.min(root.height - 60, 820)
            color: "#f5f0e8"; radius: 14
            border.color: "#c9a84c"; border.width: 2

            // Zlatna linija gore
            Rectangle{anchors.top:parent.top;anchors.left:parent.left;anchors.right:parent.right;height:6;color:"#c9a84c";radius:14}

            // Naslov
            Column {
                id: summaryTitle
                anchors.top: parent.top; anchors.topMargin: 24
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Text { anchors.horizontalCenter:parent.horizontalCenter; text:"\uD83C\uDFC6  REZULTATI IZVLACENJA  \uD83C\uDFC6"; color:"#2C1A00"; font.pixelSize:26; font.family:"Georgia"; font.bold:true; font.letterSpacing:2 }
                Text { anchors.horizontalCenter:parent.horizontalCenter; text:"Ukupno podijeljeno nagrada: " + root.historyCount; color:"#8B6914"; font.pixelSize:13; font.letterSpacing:2; opacity:0.85 }
            }

            // Tanka linija ispod naslova
            Rectangle { id:summaryDivider; anchors.top:summaryTitle.bottom; anchors.topMargin:14; anchors.horizontalCenter:parent.horizontalCenter; width:parent.width-80; height:1; color:"#c9a84c"; opacity:0.5 }

            // Scrollable lista
            ScrollView {
                id: summaryScrollView
                anchors.top: summaryDivider.bottom; anchors.topMargin: 10
                anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin:20; anchors.rightMargin:20
                anchors.bottom: summaryClose.top; anchors.bottomMargin: 10
                clip: true
                contentWidth: width
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                Column {
                    id: summaryListCol
                    width: summaryScrollView.width
                    spacing: 2

                    Repeater {
                        id: summaryRepeater
                        model: root.historyCount

                        Rectangle {
                            width: parent.width
                            height: 110
                            color: index % 2 === 0 ? "#ede6d6" : "#f5f0e8"
                            radius: 6

                            // Broj/redni broj
                            Rectangle {
                                anchors.left: parent.left; anchors.leftMargin: 16
                                anchors.verticalCenter: parent.verticalCenter
                                width: 36; height: 36; radius: 18
                                color: "#2C1A00"; border.color: "#c9a84c"; border.width: 1
                                Text { anchors.centerIn:parent; text: (index+1); color:"#c9a84c"; font.pixelSize:15; font.family:"Georgia"; font.bold:true }
                            }

                            // Slika nagrade
                            Image {
                                id: summaryNagradaImg
                                anchors.left: parent.left; anchors.leftMargin: 68
                                anchors.verticalCenter: parent.verticalCenter
                                width: 72; height: 72
                                source: appEngine.historySlika(index)
                                fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                                sourceSize.width: 144; sourceSize.height: 144
                            }

                            // Naziv nagrade
                            Column {
                                anchors.left: summaryNagradaImg.right; anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: 220; spacing: 3
                                Text { text:"NAGRADA"; color:"#8B6914"; font.pixelSize:20; font.letterSpacing:3; opacity:0.7 }
                                Text { text: appEngine.historyNagrada(index); color:"#2C1A00"; font.pixelSize:16; font.family:"Georgia"; font.bold:true; wrapMode:Text.WordWrap; width:parent.width }
                            }

                            // Separator
                            Rectangle { anchors.left:parent.left; anchors.leftMargin:330; anchors.verticalCenter:parent.verticalCenter; width:1; height:70; color:"#c9a84c"; opacity:0.3 }

                            // Logo sponzora
                            Image {
                                id: summarySponzorLogo
                                anchors.left: parent.left; anchors.leftMargin: 346
                                anchors.verticalCenter: parent.verticalCenter
                                width: 80; height: 56
                                source: appEngine.historySponzorLogo(index)
                                fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                                sourceSize.width: 160; sourceSize.height: 112
                            }

                            // Ime sponzora
                            Column {
                                anchors.left: summarySponzorLogo.right; anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 160; spacing: 3
                                Text { text:"SPONZOR"; color:"#8B6914"; font.pixelSize:9; font.letterSpacing:3; opacity:0.7 }
                                Text { text: appEngine.historySponzor(index); color:"#2C1A00"; font.pixelSize:14; font.family:"Georgia"; font.bold:true; wrapMode:Text.WordWrap; width:parent.width }
                            }

                            // Separator
                            Rectangle { anchors.left:parent.left; anchors.leftMargin:616; anchors.verticalCenter:parent.verticalCenter; width:1; height:70; color:"#c9a84c"; opacity:0.3 }

                            // Dobitnik
                            Column {
                                anchors.left: parent.left; anchors.leftMargin: 632
                                anchors.verticalCenter: parent.verticalCenter
                                width: 220; spacing: 3
                                Text { text:"DOBITNIK"; color:"#8B6914"; font.pixelSize:9; font.letterSpacing:3; opacity:0.7 }
                                Text { text: appEngine.historyWinner(index); color:"#2C1A00"; font.pixelSize:18; font.family:"Georgia"; font.bold:true; wrapMode:Text.WordWrap; width:parent.width }
                            }

                            // Akreditacija
                            Column {
                                anchors.right: parent.right; anchors.rightMargin: 20
                                anchors.verticalCenter: parent.verticalCenter
                                width: 120; spacing: 3
                                Text { text:"AKREDITACIJA"; color:"#8B6914"; font.pixelSize:9; font.letterSpacing:2; opacity:0.7 }
                                Text { text: "#" + appEngine.historyAkred(index); color:"#2C1A00"; font.pixelSize:22; font.family:"Georgia"; font.bold:true; font.letterSpacing:1 }
                            }
                        }
                    }
                }
            }

            // Dugme zatvori
            Rectangle {
                id: summaryClose
                anchors.bottom: parent.bottom; anchors.bottomMargin: 20
                anchors.horizontalCenter: parent.horizontalCenter
                width: 220; height: 48; radius: 4; color: "#2C1A00"
                border.color: "#c9a84c"; border.width: 1
                Text { anchors.centerIn:parent; text:"Zatvori"; color:"#e1d2a9"; font.pixelSize:14; font.family:"Georgia"; font.bold:true; font.letterSpacing:3 }
                MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:root.showSummary=false }
            }
        }
    }

    // ── RESET POTVRDA ─────────────────────────────────────────────────
    Rectangle {
        anchors.fill:parent;color:"#BB000000";visible:root.showResetConfirm;z:130
        Rectangle{
            anchors.centerIn:parent;width:440;height:230;color:"#f5f0e8";radius:10;border.color:"#c9a84c";border.width:2
            Column{anchors.centerIn:parent;spacing:24;width:parent.width-60
                Text{anchors.horizontalCenter:parent.horizontalCenter;text:"Resetovati izvlacenje?";color:"#2C1A00";font.pixelSize:20;font.family:"Georgia";font.bold:true}
                Text{anchors.horizontalCenter:parent.horizontalCenter;text:"Sve nagrade i dobitnici ce biti ponisteni.\nIzvlacenje krece ispocetka.";color:"#5C3D00";font.pixelSize:13;font.family:"Georgia";horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;width:parent.width}
                Row{anchors.horizontalCenter:parent.horizontalCenter;spacing:16
                    Rectangle{width:160;height:46;radius:3;color:"#8B2000"
                        Text{anchors.centerIn:parent;text:"Da, resetuj";color:"#f5f0e8";font.pixelSize:13;font.family:"Georgia";font.bold:true;font.letterSpacing:2}
                        MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:{
    nagradaAnim.stop(); winnerAnim.stop()
    root.spinning=false
    appEngine.resetAll()
    root.showResetConfirm=false
    root.showPopup=false
}}}
                    Rectangle{width:160;height:46;radius:3;color:"transparent";border.color:"#8B6914";border.width:2
                        Text{anchors.centerIn:parent;text:"Otkazi";color:"#8B6914";font.pixelSize:13;font.family:"Georgia";font.bold:true;font.letterSpacing:2}
                        MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:root.showResetConfirm=false}}
                }
            }
        }
    }

    // ── Animacije traka ───────────────────────────────────────────────
    NumberAnimation {
        id:nagradaAnim; target:root; property:"nagradaOffset"
        easing.type:Easing.OutQuart; duration:3200
        onStopped:{
            // FIX 4: ako je reset pozvan dok je animacija trajala, ne nastavljaj
            if (!root.spinning) return
            root.pickedNagrada      = appEngine.nagradaNaziv
            root.pickedNagradaSlika = appEngine.nagradaSlika
            root.pickedSponzor      = appEngine.nagradaSponzor
            root.pickedSponzorLogo  = appEngine.nagradaSponzorLogo
            prizeSpinSound.stop()
            winnerDelayTimer.start()
        }
    }
    NumberAnimation {
        id:winnerAnim; target:root; property:"winnerOffset"
        easing.type:Easing.OutQuart; duration:3500
        onStopped:{
            // FIX 4: ako je reset pozvan dok je animacija trajala, ne nastavljaj
            if (!root.spinning) return
            root.pickedWinner = appEngine.winnerIme
            root.pickedAkred  = appEngine.winnerAkred
            root.spinning     = false
            winnerSpinSound.stop()
            winSound.play()
            root.showPopup    = true
        }
    }

    Timer {
        id: winnerDelayTimer
        interval: 2000
        repeat: false
        onTriggered: {
            winnerSpinSound.play()
            startWinnerAnim()
        }
    }

    function startDraw() {
        // FIX 1: provjeri da ima preostalih nagrada prije nego krenes
        if (root.preostaloNagrada <= 0 || root.spinning) return
        root.spinning  = true
        root.showPopup = false
        prizeSpinSound.play()
        var ni = appEngine.pickNagrada()
        // FIX 1: pickNagrada vraca -1 ako nema nagrada
        if (ni < 0) { root.spinning = false; return }
        var tn = appEngine.countNagrade()
        var sn = root.nagradaOffset % (tn * root.itemWidth)
        var dn = ni * root.itemWidth - sn
        if (dn < 0) dn += tn * root.itemWidth
        nagradaAnim.from = root.nagradaOffset
        nagradaAnim.to   = root.nagradaOffset + 3 * tn * root.itemWidth + dn
        nagradaAnim.start()
    }

    function startWinnerAnim() {
        var wi=appEngine.pickWinner(), tw=appEngine.countUcesnici()
        var sw=root.winnerOffset%(tw*root.itemWidth), dw=wi*root.itemWidth-sw
        if (dw<0) dw+=tw*root.itemWidth
        winnerAnim.from=root.winnerOffset; winnerAnim.to=root.winnerOffset+3*tw*root.itemWidth+dw; winnerAnim.start()
    }
}
