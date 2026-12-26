* Anakim flash edge, 128 paths. See docs/modules.md.
* Adapted SkyWater gates. Copyright 2020 The SkyWater PDK Authors, Apache-2.0.
.subckt hd_inv_1 a y vdd vss
${prefix}h0_0 vss a y vss ${nmos} ${width}
${prefix}h0_1 vdd a y vdd ${pmos} ${mir}
.ends hd_inv_1

.subckt hd_nand2_1 a b y vdd vss
${prefix}h0_0 y a vdd vdd ${pmos} ${mir}
${prefix}h0_1 vdd b y vdd ${pmos} ${mir}
${prefix}h0_2 vss b h0_7 vss ${nmos} ${width}
${prefix}h0_3 h0_7 a y vss ${nmos} ${width}
.ends hd_nand2_1

.subckt compare sig ref high low vdd vss
Esoft x vss vol='0.5*vd*(1-tanh(512*(v(sig,ref)/vd+0.5/128)))'
Xdecision x high vdd vss hd_inv_1
Xbar high low vdd vss hd_inv_1
.ends compare

.subckt boundary left rightb ref out vdd vss
Xpair left rightb off vdd vss hd_nand2_1
Xenable off on vdd vss hd_inv_1
Ebuffer drive vss ref vss 1
${prefix}pickn out on drive vss ${nmos} ${width}
${prefix}pickp out off drive vdd ${pmos} ${mir}
.ends boundary

.subckt sys_flash_edge_128 vin out vdd vss
Rtap0 vss ref1 'rk*1k'
Rtap1 ref1 ref2 'rk*1k'
Rtap2 ref2 ref3 'rk*1k'
Rtap3 ref3 ref4 'rk*1k'
Rtap4 ref4 ref5 'rk*1k'
Rtap5 ref5 ref6 'rk*1k'
Rtap6 ref6 ref7 'rk*1k'
Rtap7 ref7 ref8 'rk*1k'
Rtap8 ref8 ref9 'rk*1k'
Rtap9 ref9 ref10 'rk*1k'
Rtap10 ref10 ref11 'rk*1k'
Rtap11 ref11 ref12 'rk*1k'
Rtap12 ref12 ref13 'rk*1k'
Rtap13 ref13 ref14 'rk*1k'
Rtap14 ref14 ref15 'rk*1k'
Rtap15 ref15 ref16 'rk*1k'
Rtap16 ref16 ref17 'rk*1k'
Rtap17 ref17 ref18 'rk*1k'
Rtap18 ref18 ref19 'rk*1k'
Rtap19 ref19 ref20 'rk*1k'
Rtap20 ref20 ref21 'rk*1k'
Rtap21 ref21 ref22 'rk*1k'
Rtap22 ref22 ref23 'rk*1k'
Rtap23 ref23 ref24 'rk*1k'
Rtap24 ref24 ref25 'rk*1k'
Rtap25 ref25 ref26 'rk*1k'
Rtap26 ref26 ref27 'rk*1k'
Rtap27 ref27 ref28 'rk*1k'
Rtap28 ref28 ref29 'rk*1k'
Rtap29 ref29 ref30 'rk*1k'
Rtap30 ref30 ref31 'rk*1k'
Rtap31 ref31 ref32 'rk*1k'
Rtap32 ref32 ref33 'rk*1k'
Rtap33 ref33 ref34 'rk*1k'
Rtap34 ref34 ref35 'rk*1k'
Rtap35 ref35 ref36 'rk*1k'
Rtap36 ref36 ref37 'rk*1k'
Rtap37 ref37 ref38 'rk*1k'
Rtap38 ref38 ref39 'rk*1k'
Rtap39 ref39 ref40 'rk*1k'
Rtap40 ref40 ref41 'rk*1k'
Rtap41 ref41 ref42 'rk*1k'
Rtap42 ref42 ref43 'rk*1k'
Rtap43 ref43 ref44 'rk*1k'
Rtap44 ref44 ref45 'rk*1k'
Rtap45 ref45 ref46 'rk*1k'
Rtap46 ref46 ref47 'rk*1k'
Rtap47 ref47 ref48 'rk*1k'
Rtap48 ref48 ref49 'rk*1k'
Rtap49 ref49 ref50 'rk*1k'
Rtap50 ref50 ref51 'rk*1k'
Rtap51 ref51 ref52 'rk*1k'
Rtap52 ref52 ref53 'rk*1k'
Rtap53 ref53 ref54 'rk*1k'
Rtap54 ref54 ref55 'rk*1k'
Rtap55 ref55 ref56 'rk*1k'
Rtap56 ref56 ref57 'rk*1k'
Rtap57 ref57 ref58 'rk*1k'
Rtap58 ref58 ref59 'rk*1k'
Rtap59 ref59 ref60 'rk*1k'
Rtap60 ref60 ref61 'rk*1k'
Rtap61 ref61 ref62 'rk*1k'
Rtap62 ref62 ref63 'rk*1k'
Rtap63 ref63 ref64 'rk*1k'
Rtap64 ref64 ref65 'rk*1k'
Rtap65 ref65 ref66 'rk*1k'
Rtap66 ref66 ref67 'rk*1k'
Rtap67 ref67 ref68 'rk*1k'
Rtap68 ref68 ref69 'rk*1k'
Rtap69 ref69 ref70 'rk*1k'
Rtap70 ref70 ref71 'rk*1k'
Rtap71 ref71 ref72 'rk*1k'
Rtap72 ref72 ref73 'rk*1k'
Rtap73 ref73 ref74 'rk*1k'
Rtap74 ref74 ref75 'rk*1k'
Rtap75 ref75 ref76 'rk*1k'
Rtap76 ref76 ref77 'rk*1k'
Rtap77 ref77 ref78 'rk*1k'
Rtap78 ref78 ref79 'rk*1k'
Rtap79 ref79 ref80 'rk*1k'
Rtap80 ref80 ref81 'rk*1k'
Rtap81 ref81 ref82 'rk*1k'
Rtap82 ref82 ref83 'rk*1k'
Rtap83 ref83 ref84 'rk*1k'
Rtap84 ref84 ref85 'rk*1k'
Rtap85 ref85 ref86 'rk*1k'
Rtap86 ref86 ref87 'rk*1k'
Rtap87 ref87 ref88 'rk*1k'
Rtap88 ref88 ref89 'rk*1k'
Rtap89 ref89 ref90 'rk*1k'
Rtap90 ref90 ref91 'rk*1k'
Rtap91 ref91 ref92 'rk*1k'
Rtap92 ref92 ref93 'rk*1k'
Rtap93 ref93 ref94 'rk*1k'
Rtap94 ref94 ref95 'rk*1k'
Rtap95 ref95 ref96 'rk*1k'
Rtap96 ref96 ref97 'rk*1k'
Rtap97 ref97 ref98 'rk*1k'
Rtap98 ref98 ref99 'rk*1k'
Rtap99 ref99 ref100 'rk*1k'
Rtap100 ref100 ref101 'rk*1k'
Rtap101 ref101 ref102 'rk*1k'
Rtap102 ref102 ref103 'rk*1k'
Rtap103 ref103 ref104 'rk*1k'
Rtap104 ref104 ref105 'rk*1k'
Rtap105 ref105 ref106 'rk*1k'
Rtap106 ref106 ref107 'rk*1k'
Rtap107 ref107 ref108 'rk*1k'
Rtap108 ref108 ref109 'rk*1k'
Rtap109 ref109 ref110 'rk*1k'
Rtap110 ref110 ref111 'rk*1k'
Rtap111 ref111 ref112 'rk*1k'
Rtap112 ref112 ref113 'rk*1k'
Rtap113 ref113 ref114 'rk*1k'
Rtap114 ref114 ref115 'rk*1k'
Rtap115 ref115 ref116 'rk*1k'
Rtap116 ref116 ref117 'rk*1k'
Rtap117 ref117 ref118 'rk*1k'
Rtap118 ref118 ref119 'rk*1k'
Rtap119 ref119 ref120 'rk*1k'
Rtap120 ref120 ref121 'rk*1k'
Rtap121 ref121 ref122 'rk*1k'
Rtap122 ref122 ref123 'rk*1k'
Rtap123 ref123 ref124 'rk*1k'
Rtap124 ref124 ref125 'rk*1k'
Rtap125 ref125 ref126 'rk*1k'
Rtap126 ref126 ref127 'rk*1k'
Rtap127 ref127 vdd 'rk*1k'
Xdecision1 vin ref1 high1 low1 vdd vss compare
Xdecision2 vin ref2 high2 low2 vdd vss compare
Xdecision3 vin ref3 high3 low3 vdd vss compare
Xdecision4 vin ref4 high4 low4 vdd vss compare
Xdecision5 vin ref5 high5 low5 vdd vss compare
Xdecision6 vin ref6 high6 low6 vdd vss compare
Xdecision7 vin ref7 high7 low7 vdd vss compare
Xdecision8 vin ref8 high8 low8 vdd vss compare
Xdecision9 vin ref9 high9 low9 vdd vss compare
Xdecision10 vin ref10 high10 low10 vdd vss compare
Xdecision11 vin ref11 high11 low11 vdd vss compare
Xdecision12 vin ref12 high12 low12 vdd vss compare
Xdecision13 vin ref13 high13 low13 vdd vss compare
Xdecision14 vin ref14 high14 low14 vdd vss compare
Xdecision15 vin ref15 high15 low15 vdd vss compare
Xdecision16 vin ref16 high16 low16 vdd vss compare
Xdecision17 vin ref17 high17 low17 vdd vss compare
Xdecision18 vin ref18 high18 low18 vdd vss compare
Xdecision19 vin ref19 high19 low19 vdd vss compare
Xdecision20 vin ref20 high20 low20 vdd vss compare
Xdecision21 vin ref21 high21 low21 vdd vss compare
Xdecision22 vin ref22 high22 low22 vdd vss compare
Xdecision23 vin ref23 high23 low23 vdd vss compare
Xdecision24 vin ref24 high24 low24 vdd vss compare
Xdecision25 vin ref25 high25 low25 vdd vss compare
Xdecision26 vin ref26 high26 low26 vdd vss compare
Xdecision27 vin ref27 high27 low27 vdd vss compare
Xdecision28 vin ref28 high28 low28 vdd vss compare
Xdecision29 vin ref29 high29 low29 vdd vss compare
Xdecision30 vin ref30 high30 low30 vdd vss compare
Xdecision31 vin ref31 high31 low31 vdd vss compare
Xdecision32 vin ref32 high32 low32 vdd vss compare
Xdecision33 vin ref33 high33 low33 vdd vss compare
Xdecision34 vin ref34 high34 low34 vdd vss compare
Xdecision35 vin ref35 high35 low35 vdd vss compare
Xdecision36 vin ref36 high36 low36 vdd vss compare
Xdecision37 vin ref37 high37 low37 vdd vss compare
Xdecision38 vin ref38 high38 low38 vdd vss compare
Xdecision39 vin ref39 high39 low39 vdd vss compare
Xdecision40 vin ref40 high40 low40 vdd vss compare
Xdecision41 vin ref41 high41 low41 vdd vss compare
Xdecision42 vin ref42 high42 low42 vdd vss compare
Xdecision43 vin ref43 high43 low43 vdd vss compare
Xdecision44 vin ref44 high44 low44 vdd vss compare
Xdecision45 vin ref45 high45 low45 vdd vss compare
Xdecision46 vin ref46 high46 low46 vdd vss compare
Xdecision47 vin ref47 high47 low47 vdd vss compare
Xdecision48 vin ref48 high48 low48 vdd vss compare
Xdecision49 vin ref49 high49 low49 vdd vss compare
Xdecision50 vin ref50 high50 low50 vdd vss compare
Xdecision51 vin ref51 high51 low51 vdd vss compare
Xdecision52 vin ref52 high52 low52 vdd vss compare
Xdecision53 vin ref53 high53 low53 vdd vss compare
Xdecision54 vin ref54 high54 low54 vdd vss compare
Xdecision55 vin ref55 high55 low55 vdd vss compare
Xdecision56 vin ref56 high56 low56 vdd vss compare
Xdecision57 vin ref57 high57 low57 vdd vss compare
Xdecision58 vin ref58 high58 low58 vdd vss compare
Xdecision59 vin ref59 high59 low59 vdd vss compare
Xdecision60 vin ref60 high60 low60 vdd vss compare
Xdecision61 vin ref61 high61 low61 vdd vss compare
Xdecision62 vin ref62 high62 low62 vdd vss compare
Xdecision63 vin ref63 high63 low63 vdd vss compare
Xdecision64 vin ref64 high64 low64 vdd vss compare
Xdecision65 vin ref65 high65 low65 vdd vss compare
Xdecision66 vin ref66 high66 low66 vdd vss compare
Xdecision67 vin ref67 high67 low67 vdd vss compare
Xdecision68 vin ref68 high68 low68 vdd vss compare
Xdecision69 vin ref69 high69 low69 vdd vss compare
Xdecision70 vin ref70 high70 low70 vdd vss compare
Xdecision71 vin ref71 high71 low71 vdd vss compare
Xdecision72 vin ref72 high72 low72 vdd vss compare
Xdecision73 vin ref73 high73 low73 vdd vss compare
Xdecision74 vin ref74 high74 low74 vdd vss compare
Xdecision75 vin ref75 high75 low75 vdd vss compare
Xdecision76 vin ref76 high76 low76 vdd vss compare
Xdecision77 vin ref77 high77 low77 vdd vss compare
Xdecision78 vin ref78 high78 low78 vdd vss compare
Xdecision79 vin ref79 high79 low79 vdd vss compare
Xdecision80 vin ref80 high80 low80 vdd vss compare
Xdecision81 vin ref81 high81 low81 vdd vss compare
Xdecision82 vin ref82 high82 low82 vdd vss compare
Xdecision83 vin ref83 high83 low83 vdd vss compare
Xdecision84 vin ref84 high84 low84 vdd vss compare
Xdecision85 vin ref85 high85 low85 vdd vss compare
Xdecision86 vin ref86 high86 low86 vdd vss compare
Xdecision87 vin ref87 high87 low87 vdd vss compare
Xdecision88 vin ref88 high88 low88 vdd vss compare
Xdecision89 vin ref89 high89 low89 vdd vss compare
Xdecision90 vin ref90 high90 low90 vdd vss compare
Xdecision91 vin ref91 high91 low91 vdd vss compare
Xdecision92 vin ref92 high92 low92 vdd vss compare
Xdecision93 vin ref93 high93 low93 vdd vss compare
Xdecision94 vin ref94 high94 low94 vdd vss compare
Xdecision95 vin ref95 high95 low95 vdd vss compare
Xdecision96 vin ref96 high96 low96 vdd vss compare
Xdecision97 vin ref97 high97 low97 vdd vss compare
Xdecision98 vin ref98 high98 low98 vdd vss compare
Xdecision99 vin ref99 high99 low99 vdd vss compare
Xdecision100 vin ref100 high100 low100 vdd vss compare
Xdecision101 vin ref101 high101 low101 vdd vss compare
Xdecision102 vin ref102 high102 low102 vdd vss compare
Xdecision103 vin ref103 high103 low103 vdd vss compare
Xdecision104 vin ref104 high104 low104 vdd vss compare
Xdecision105 vin ref105 high105 low105 vdd vss compare
Xdecision106 vin ref106 high106 low106 vdd vss compare
Xdecision107 vin ref107 high107 low107 vdd vss compare
Xdecision108 vin ref108 high108 low108 vdd vss compare
Xdecision109 vin ref109 high109 low109 vdd vss compare
Xdecision110 vin ref110 high110 low110 vdd vss compare
Xdecision111 vin ref111 high111 low111 vdd vss compare
Xdecision112 vin ref112 high112 low112 vdd vss compare
Xdecision113 vin ref113 high113 low113 vdd vss compare
Xdecision114 vin ref114 high114 low114 vdd vss compare
Xdecision115 vin ref115 high115 low115 vdd vss compare
Xdecision116 vin ref116 high116 low116 vdd vss compare
Xdecision117 vin ref117 high117 low117 vdd vss compare
Xdecision118 vin ref118 high118 low118 vdd vss compare
Xdecision119 vin ref119 high119 low119 vdd vss compare
Xdecision120 vin ref120 high120 low120 vdd vss compare
Xdecision121 vin ref121 high121 low121 vdd vss compare
Xdecision122 vin ref122 high122 low122 vdd vss compare
Xdecision123 vin ref123 high123 low123 vdd vss compare
Xdecision124 vin ref124 high124 low124 vdd vss compare
Xdecision125 vin ref125 high125 low125 vdd vss compare
Xdecision126 vin ref126 high126 low126 vdd vss compare
Xdecision127 vin ref127 high127 low127 vdd vss compare
Xedge0 vdd low1 vss out vdd vss boundary
Xedge1 high1 low2 ref1 out vdd vss boundary
Xedge2 high2 low3 ref2 out vdd vss boundary
Xedge3 high3 low4 ref3 out vdd vss boundary
Xedge4 high4 low5 ref4 out vdd vss boundary
Xedge5 high5 low6 ref5 out vdd vss boundary
Xedge6 high6 low7 ref6 out vdd vss boundary
Xedge7 high7 low8 ref7 out vdd vss boundary
Xedge8 high8 low9 ref8 out vdd vss boundary
Xedge9 high9 low10 ref9 out vdd vss boundary
Xedge10 high10 low11 ref10 out vdd vss boundary
Xedge11 high11 low12 ref11 out vdd vss boundary
Xedge12 high12 low13 ref12 out vdd vss boundary
Xedge13 high13 low14 ref13 out vdd vss boundary
Xedge14 high14 low15 ref14 out vdd vss boundary
Xedge15 high15 low16 ref15 out vdd vss boundary
Xedge16 high16 low17 ref16 out vdd vss boundary
Xedge17 high17 low18 ref17 out vdd vss boundary
Xedge18 high18 low19 ref18 out vdd vss boundary
Xedge19 high19 low20 ref19 out vdd vss boundary
Xedge20 high20 low21 ref20 out vdd vss boundary
Xedge21 high21 low22 ref21 out vdd vss boundary
Xedge22 high22 low23 ref22 out vdd vss boundary
Xedge23 high23 low24 ref23 out vdd vss boundary
Xedge24 high24 low25 ref24 out vdd vss boundary
Xedge25 high25 low26 ref25 out vdd vss boundary
Xedge26 high26 low27 ref26 out vdd vss boundary
Xedge27 high27 low28 ref27 out vdd vss boundary
Xedge28 high28 low29 ref28 out vdd vss boundary
Xedge29 high29 low30 ref29 out vdd vss boundary
Xedge30 high30 low31 ref30 out vdd vss boundary
Xedge31 high31 low32 ref31 out vdd vss boundary
Xedge32 high32 low33 ref32 out vdd vss boundary
Xedge33 high33 low34 ref33 out vdd vss boundary
Xedge34 high34 low35 ref34 out vdd vss boundary
Xedge35 high35 low36 ref35 out vdd vss boundary
Xedge36 high36 low37 ref36 out vdd vss boundary
Xedge37 high37 low38 ref37 out vdd vss boundary
Xedge38 high38 low39 ref38 out vdd vss boundary
Xedge39 high39 low40 ref39 out vdd vss boundary
Xedge40 high40 low41 ref40 out vdd vss boundary
Xedge41 high41 low42 ref41 out vdd vss boundary
Xedge42 high42 low43 ref42 out vdd vss boundary
Xedge43 high43 low44 ref43 out vdd vss boundary
Xedge44 high44 low45 ref44 out vdd vss boundary
Xedge45 high45 low46 ref45 out vdd vss boundary
Xedge46 high46 low47 ref46 out vdd vss boundary
Xedge47 high47 low48 ref47 out vdd vss boundary
Xedge48 high48 low49 ref48 out vdd vss boundary
Xedge49 high49 low50 ref49 out vdd vss boundary
Xedge50 high50 low51 ref50 out vdd vss boundary
Xedge51 high51 low52 ref51 out vdd vss boundary
Xedge52 high52 low53 ref52 out vdd vss boundary
Xedge53 high53 low54 ref53 out vdd vss boundary
Xedge54 high54 low55 ref54 out vdd vss boundary
Xedge55 high55 low56 ref55 out vdd vss boundary
Xedge56 high56 low57 ref56 out vdd vss boundary
Xedge57 high57 low58 ref57 out vdd vss boundary
Xedge58 high58 low59 ref58 out vdd vss boundary
Xedge59 high59 low60 ref59 out vdd vss boundary
Xedge60 high60 low61 ref60 out vdd vss boundary
Xedge61 high61 low62 ref61 out vdd vss boundary
Xedge62 high62 low63 ref62 out vdd vss boundary
Xedge63 high63 low64 ref63 out vdd vss boundary
Xedge64 high64 low65 ref64 out vdd vss boundary
Xedge65 high65 low66 ref65 out vdd vss boundary
Xedge66 high66 low67 ref66 out vdd vss boundary
Xedge67 high67 low68 ref67 out vdd vss boundary
Xedge68 high68 low69 ref68 out vdd vss boundary
Xedge69 high69 low70 ref69 out vdd vss boundary
Xedge70 high70 low71 ref70 out vdd vss boundary
Xedge71 high71 low72 ref71 out vdd vss boundary
Xedge72 high72 low73 ref72 out vdd vss boundary
Xedge73 high73 low74 ref73 out vdd vss boundary
Xedge74 high74 low75 ref74 out vdd vss boundary
Xedge75 high75 low76 ref75 out vdd vss boundary
Xedge76 high76 low77 ref76 out vdd vss boundary
Xedge77 high77 low78 ref77 out vdd vss boundary
Xedge78 high78 low79 ref78 out vdd vss boundary
Xedge79 high79 low80 ref79 out vdd vss boundary
Xedge80 high80 low81 ref80 out vdd vss boundary
Xedge81 high81 low82 ref81 out vdd vss boundary
Xedge82 high82 low83 ref82 out vdd vss boundary
Xedge83 high83 low84 ref83 out vdd vss boundary
Xedge84 high84 low85 ref84 out vdd vss boundary
Xedge85 high85 low86 ref85 out vdd vss boundary
Xedge86 high86 low87 ref86 out vdd vss boundary
Xedge87 high87 low88 ref87 out vdd vss boundary
Xedge88 high88 low89 ref88 out vdd vss boundary
Xedge89 high89 low90 ref89 out vdd vss boundary
Xedge90 high90 low91 ref90 out vdd vss boundary
Xedge91 high91 low92 ref91 out vdd vss boundary
Xedge92 high92 low93 ref92 out vdd vss boundary
Xedge93 high93 low94 ref93 out vdd vss boundary
Xedge94 high94 low95 ref94 out vdd vss boundary
Xedge95 high95 low96 ref95 out vdd vss boundary
Xedge96 high96 low97 ref96 out vdd vss boundary
Xedge97 high97 low98 ref97 out vdd vss boundary
Xedge98 high98 low99 ref98 out vdd vss boundary
Xedge99 high99 low100 ref99 out vdd vss boundary
Xedge100 high100 low101 ref100 out vdd vss boundary
Xedge101 high101 low102 ref101 out vdd vss boundary
Xedge102 high102 low103 ref102 out vdd vss boundary
Xedge103 high103 low104 ref103 out vdd vss boundary
Xedge104 high104 low105 ref104 out vdd vss boundary
Xedge105 high105 low106 ref105 out vdd vss boundary
Xedge106 high106 low107 ref106 out vdd vss boundary
Xedge107 high107 low108 ref107 out vdd vss boundary
Xedge108 high108 low109 ref108 out vdd vss boundary
Xedge109 high109 low110 ref109 out vdd vss boundary
Xedge110 high110 low111 ref110 out vdd vss boundary
Xedge111 high111 low112 ref111 out vdd vss boundary
Xedge112 high112 low113 ref112 out vdd vss boundary
Xedge113 high113 low114 ref113 out vdd vss boundary
Xedge114 high114 low115 ref114 out vdd vss boundary
Xedge115 high115 low116 ref115 out vdd vss boundary
Xedge116 high116 low117 ref116 out vdd vss boundary
Xedge117 high117 low118 ref117 out vdd vss boundary
Xedge118 high118 low119 ref118 out vdd vss boundary
Xedge119 high119 low120 ref119 out vdd vss boundary
Xedge120 high120 low121 ref120 out vdd vss boundary
Xedge121 high121 low122 ref121 out vdd vss boundary
Xedge122 high122 low123 ref122 out vdd vss boundary
Xedge123 high123 low124 ref123 out vdd vss boundary
Xedge124 high124 low125 ref124 out vdd vss boundary
Xedge125 high125 low126 ref125 out vdd vss boundary
Xedge126 high126 low127 ref126 out vdd vss boundary
Xedge127 high127 vdd ref127 out vdd vss boundary
.ends sys_flash_edge_128
