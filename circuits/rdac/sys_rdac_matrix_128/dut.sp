* Anakim rdac matrix, 128 paths. See docs/modules.md.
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

.subckt hd_buf_1 a y vdd vss
${prefix}h0_0 vss h0_6 y vss ${nmos} ${width}
${prefix}h0_1 h0_6 a vdd vdd ${pmos} ${mir}
${prefix}h0_2 h0_6 a vss vss ${nmos} ${width}
${prefix}h0_3 vdd h0_6 y vdd ${pmos} ${mir}
.ends hd_buf_1

.subckt predecode vin r0 r1 r2 r3 r4 r5 r6 r7 r8 r9 r10 r11 r12 r13 r14 r15 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(127,floor(128*v(vin,vss)/vd+0.001))*vd/128'
Erow row vss vol='floor(16*v(word,vss)/vd+0.001)*vd/16'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Er3 ur3 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-3))'
Xr3 ur3 r3 vdd vss hd_buf_1
Er4 ur4 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-4))'
Xr4 ur4 r4 vdd vss hd_buf_1
Er5 ur5 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-5))'
Xr5 ur5 r5 vdd vss hd_buf_1
Er6 ur6 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-6))'
Xr6 ur6 r6 vdd vss hd_buf_1
Er7 ur7 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-7))'
Xr7 ur7 r7 vdd vss hd_buf_1
Er8 ur8 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-8))'
Xr8 ur8 r8 vdd vss hd_buf_1
Er9 ur9 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-9))'
Xr9 ur9 r9 vdd vss hd_buf_1
Er10 ur10 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-10))'
Xr10 ur10 r10 vdd vss hd_buf_1
Er11 ur11 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-11))'
Xr11 ur11 r11 vdd vss hd_buf_1
Er12 ur12 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-12))'
Xr12 ur12 r12 vdd vss hd_buf_1
Er13 ur13 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-13))'
Xr13 ur13 r13 vdd vss hd_buf_1
Er14 ur14 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-14))'
Xr14 ur14 r14 vdd vss hd_buf_1
Er15 ur15 vss vol='vd*max(0,1-abs(16*v(row,vss)/vd-15))'
Xr15 ur15 r15 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,1-abs(128*v(col,vss)/vd-7))'
Xc7 uc7 c7 vdd vss hd_buf_1
.ends predecode

.subckt selectunit row col en enb vdd vss
Xmatch row col enb vdd vss hd_nand2_1
Xbar enb en vdd vss hd_inv_1
.ends selectunit

.subckt contact ref en enb bus vdd vss
${prefix}tapn bus en ref vss ${nmos} ${width}
${prefix}tapp bus enb ref vdd ${pmos} ${mir}
.ends contact

.subckt sys_rdac_matrix_128 vin out vdd vss
Xdecode vin r0 r1 r2 r3 r4 r5 r6 r7 r8 r9 r10 r11 r12 r13 r14 r15 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
Xsel0 r0 c0 en0 enb0 vdd vss selectunit
Xsel1 r0 c1 en1 enb1 vdd vss selectunit
Xsel2 r0 c2 en2 enb2 vdd vss selectunit
Xsel3 r0 c3 en3 enb3 vdd vss selectunit
Xsel4 r0 c4 en4 enb4 vdd vss selectunit
Xsel5 r0 c5 en5 enb5 vdd vss selectunit
Xsel6 r0 c6 en6 enb6 vdd vss selectunit
Xsel7 r0 c7 en7 enb7 vdd vss selectunit
Xsel8 r1 c0 en8 enb8 vdd vss selectunit
Xsel9 r1 c1 en9 enb9 vdd vss selectunit
Xsel10 r1 c2 en10 enb10 vdd vss selectunit
Xsel11 r1 c3 en11 enb11 vdd vss selectunit
Xsel12 r1 c4 en12 enb12 vdd vss selectunit
Xsel13 r1 c5 en13 enb13 vdd vss selectunit
Xsel14 r1 c6 en14 enb14 vdd vss selectunit
Xsel15 r1 c7 en15 enb15 vdd vss selectunit
Xsel16 r2 c0 en16 enb16 vdd vss selectunit
Xsel17 r2 c1 en17 enb17 vdd vss selectunit
Xsel18 r2 c2 en18 enb18 vdd vss selectunit
Xsel19 r2 c3 en19 enb19 vdd vss selectunit
Xsel20 r2 c4 en20 enb20 vdd vss selectunit
Xsel21 r2 c5 en21 enb21 vdd vss selectunit
Xsel22 r2 c6 en22 enb22 vdd vss selectunit
Xsel23 r2 c7 en23 enb23 vdd vss selectunit
Xsel24 r3 c0 en24 enb24 vdd vss selectunit
Xsel25 r3 c1 en25 enb25 vdd vss selectunit
Xsel26 r3 c2 en26 enb26 vdd vss selectunit
Xsel27 r3 c3 en27 enb27 vdd vss selectunit
Xsel28 r3 c4 en28 enb28 vdd vss selectunit
Xsel29 r3 c5 en29 enb29 vdd vss selectunit
Xsel30 r3 c6 en30 enb30 vdd vss selectunit
Xsel31 r3 c7 en31 enb31 vdd vss selectunit
Xsel32 r4 c0 en32 enb32 vdd vss selectunit
Xsel33 r4 c1 en33 enb33 vdd vss selectunit
Xsel34 r4 c2 en34 enb34 vdd vss selectunit
Xsel35 r4 c3 en35 enb35 vdd vss selectunit
Xsel36 r4 c4 en36 enb36 vdd vss selectunit
Xsel37 r4 c5 en37 enb37 vdd vss selectunit
Xsel38 r4 c6 en38 enb38 vdd vss selectunit
Xsel39 r4 c7 en39 enb39 vdd vss selectunit
Xsel40 r5 c0 en40 enb40 vdd vss selectunit
Xsel41 r5 c1 en41 enb41 vdd vss selectunit
Xsel42 r5 c2 en42 enb42 vdd vss selectunit
Xsel43 r5 c3 en43 enb43 vdd vss selectunit
Xsel44 r5 c4 en44 enb44 vdd vss selectunit
Xsel45 r5 c5 en45 enb45 vdd vss selectunit
Xsel46 r5 c6 en46 enb46 vdd vss selectunit
Xsel47 r5 c7 en47 enb47 vdd vss selectunit
Xsel48 r6 c0 en48 enb48 vdd vss selectunit
Xsel49 r6 c1 en49 enb49 vdd vss selectunit
Xsel50 r6 c2 en50 enb50 vdd vss selectunit
Xsel51 r6 c3 en51 enb51 vdd vss selectunit
Xsel52 r6 c4 en52 enb52 vdd vss selectunit
Xsel53 r6 c5 en53 enb53 vdd vss selectunit
Xsel54 r6 c6 en54 enb54 vdd vss selectunit
Xsel55 r6 c7 en55 enb55 vdd vss selectunit
Xsel56 r7 c0 en56 enb56 vdd vss selectunit
Xsel57 r7 c1 en57 enb57 vdd vss selectunit
Xsel58 r7 c2 en58 enb58 vdd vss selectunit
Xsel59 r7 c3 en59 enb59 vdd vss selectunit
Xsel60 r7 c4 en60 enb60 vdd vss selectunit
Xsel61 r7 c5 en61 enb61 vdd vss selectunit
Xsel62 r7 c6 en62 enb62 vdd vss selectunit
Xsel63 r7 c7 en63 enb63 vdd vss selectunit
Xsel64 r8 c0 en64 enb64 vdd vss selectunit
Xsel65 r8 c1 en65 enb65 vdd vss selectunit
Xsel66 r8 c2 en66 enb66 vdd vss selectunit
Xsel67 r8 c3 en67 enb67 vdd vss selectunit
Xsel68 r8 c4 en68 enb68 vdd vss selectunit
Xsel69 r8 c5 en69 enb69 vdd vss selectunit
Xsel70 r8 c6 en70 enb70 vdd vss selectunit
Xsel71 r8 c7 en71 enb71 vdd vss selectunit
Xsel72 r9 c0 en72 enb72 vdd vss selectunit
Xsel73 r9 c1 en73 enb73 vdd vss selectunit
Xsel74 r9 c2 en74 enb74 vdd vss selectunit
Xsel75 r9 c3 en75 enb75 vdd vss selectunit
Xsel76 r9 c4 en76 enb76 vdd vss selectunit
Xsel77 r9 c5 en77 enb77 vdd vss selectunit
Xsel78 r9 c6 en78 enb78 vdd vss selectunit
Xsel79 r9 c7 en79 enb79 vdd vss selectunit
Xsel80 r10 c0 en80 enb80 vdd vss selectunit
Xsel81 r10 c1 en81 enb81 vdd vss selectunit
Xsel82 r10 c2 en82 enb82 vdd vss selectunit
Xsel83 r10 c3 en83 enb83 vdd vss selectunit
Xsel84 r10 c4 en84 enb84 vdd vss selectunit
Xsel85 r10 c5 en85 enb85 vdd vss selectunit
Xsel86 r10 c6 en86 enb86 vdd vss selectunit
Xsel87 r10 c7 en87 enb87 vdd vss selectunit
Xsel88 r11 c0 en88 enb88 vdd vss selectunit
Xsel89 r11 c1 en89 enb89 vdd vss selectunit
Xsel90 r11 c2 en90 enb90 vdd vss selectunit
Xsel91 r11 c3 en91 enb91 vdd vss selectunit
Xsel92 r11 c4 en92 enb92 vdd vss selectunit
Xsel93 r11 c5 en93 enb93 vdd vss selectunit
Xsel94 r11 c6 en94 enb94 vdd vss selectunit
Xsel95 r11 c7 en95 enb95 vdd vss selectunit
Xsel96 r12 c0 en96 enb96 vdd vss selectunit
Xsel97 r12 c1 en97 enb97 vdd vss selectunit
Xsel98 r12 c2 en98 enb98 vdd vss selectunit
Xsel99 r12 c3 en99 enb99 vdd vss selectunit
Xsel100 r12 c4 en100 enb100 vdd vss selectunit
Xsel101 r12 c5 en101 enb101 vdd vss selectunit
Xsel102 r12 c6 en102 enb102 vdd vss selectunit
Xsel103 r12 c7 en103 enb103 vdd vss selectunit
Xsel104 r13 c0 en104 enb104 vdd vss selectunit
Xsel105 r13 c1 en105 enb105 vdd vss selectunit
Xsel106 r13 c2 en106 enb106 vdd vss selectunit
Xsel107 r13 c3 en107 enb107 vdd vss selectunit
Xsel108 r13 c4 en108 enb108 vdd vss selectunit
Xsel109 r13 c5 en109 enb109 vdd vss selectunit
Xsel110 r13 c6 en110 enb110 vdd vss selectunit
Xsel111 r13 c7 en111 enb111 vdd vss selectunit
Xsel112 r14 c0 en112 enb112 vdd vss selectunit
Xsel113 r14 c1 en113 enb113 vdd vss selectunit
Xsel114 r14 c2 en114 enb114 vdd vss selectunit
Xsel115 r14 c3 en115 enb115 vdd vss selectunit
Xsel116 r14 c4 en116 enb116 vdd vss selectunit
Xsel117 r14 c5 en117 enb117 vdd vss selectunit
Xsel118 r14 c6 en118 enb118 vdd vss selectunit
Xsel119 r14 c7 en119 enb119 vdd vss selectunit
Xsel120 r15 c0 en120 enb120 vdd vss selectunit
Xsel121 r15 c1 en121 enb121 vdd vss selectunit
Xsel122 r15 c2 en122 enb122 vdd vss selectunit
Xsel123 r15 c3 en123 enb123 vdd vss selectunit
Xsel124 r15 c4 en124 enb124 vdd vss selectunit
Xsel125 r15 c5 en125 enb125 vdd vss selectunit
Xsel126 r15 c6 en126 enb126 vdd vss selectunit
Xsel127 r15 c7 en127 enb127 vdd vss selectunit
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
Xtap0 vss en0 enb0 bank0 vdd vss contact
Xtap1 ref1 en1 enb1 bank0 vdd vss contact
Xtap2 ref2 en2 enb2 bank0 vdd vss contact
Xtap3 ref3 en3 enb3 bank0 vdd vss contact
Xtap4 ref4 en4 enb4 bank0 vdd vss contact
Xtap5 ref5 en5 enb5 bank0 vdd vss contact
Xtap6 ref6 en6 enb6 bank0 vdd vss contact
Xtap7 ref7 en7 enb7 bank0 vdd vss contact
Xtap8 ref8 en8 enb8 bank1 vdd vss contact
Xtap9 ref9 en9 enb9 bank1 vdd vss contact
Xtap10 ref10 en10 enb10 bank1 vdd vss contact
Xtap11 ref11 en11 enb11 bank1 vdd vss contact
Xtap12 ref12 en12 enb12 bank1 vdd vss contact
Xtap13 ref13 en13 enb13 bank1 vdd vss contact
Xtap14 ref14 en14 enb14 bank1 vdd vss contact
Xtap15 ref15 en15 enb15 bank1 vdd vss contact
Xtap16 ref16 en16 enb16 bank2 vdd vss contact
Xtap17 ref17 en17 enb17 bank2 vdd vss contact
Xtap18 ref18 en18 enb18 bank2 vdd vss contact
Xtap19 ref19 en19 enb19 bank2 vdd vss contact
Xtap20 ref20 en20 enb20 bank2 vdd vss contact
Xtap21 ref21 en21 enb21 bank2 vdd vss contact
Xtap22 ref22 en22 enb22 bank2 vdd vss contact
Xtap23 ref23 en23 enb23 bank2 vdd vss contact
Xtap24 ref24 en24 enb24 bank3 vdd vss contact
Xtap25 ref25 en25 enb25 bank3 vdd vss contact
Xtap26 ref26 en26 enb26 bank3 vdd vss contact
Xtap27 ref27 en27 enb27 bank3 vdd vss contact
Xtap28 ref28 en28 enb28 bank3 vdd vss contact
Xtap29 ref29 en29 enb29 bank3 vdd vss contact
Xtap30 ref30 en30 enb30 bank3 vdd vss contact
Xtap31 ref31 en31 enb31 bank3 vdd vss contact
Xtap32 ref32 en32 enb32 bank4 vdd vss contact
Xtap33 ref33 en33 enb33 bank4 vdd vss contact
Xtap34 ref34 en34 enb34 bank4 vdd vss contact
Xtap35 ref35 en35 enb35 bank4 vdd vss contact
Xtap36 ref36 en36 enb36 bank4 vdd vss contact
Xtap37 ref37 en37 enb37 bank4 vdd vss contact
Xtap38 ref38 en38 enb38 bank4 vdd vss contact
Xtap39 ref39 en39 enb39 bank4 vdd vss contact
Xtap40 ref40 en40 enb40 bank5 vdd vss contact
Xtap41 ref41 en41 enb41 bank5 vdd vss contact
Xtap42 ref42 en42 enb42 bank5 vdd vss contact
Xtap43 ref43 en43 enb43 bank5 vdd vss contact
Xtap44 ref44 en44 enb44 bank5 vdd vss contact
Xtap45 ref45 en45 enb45 bank5 vdd vss contact
Xtap46 ref46 en46 enb46 bank5 vdd vss contact
Xtap47 ref47 en47 enb47 bank5 vdd vss contact
Xtap48 ref48 en48 enb48 bank6 vdd vss contact
Xtap49 ref49 en49 enb49 bank6 vdd vss contact
Xtap50 ref50 en50 enb50 bank6 vdd vss contact
Xtap51 ref51 en51 enb51 bank6 vdd vss contact
Xtap52 ref52 en52 enb52 bank6 vdd vss contact
Xtap53 ref53 en53 enb53 bank6 vdd vss contact
Xtap54 ref54 en54 enb54 bank6 vdd vss contact
Xtap55 ref55 en55 enb55 bank6 vdd vss contact
Xtap56 ref56 en56 enb56 bank7 vdd vss contact
Xtap57 ref57 en57 enb57 bank7 vdd vss contact
Xtap58 ref58 en58 enb58 bank7 vdd vss contact
Xtap59 ref59 en59 enb59 bank7 vdd vss contact
Xtap60 ref60 en60 enb60 bank7 vdd vss contact
Xtap61 ref61 en61 enb61 bank7 vdd vss contact
Xtap62 ref62 en62 enb62 bank7 vdd vss contact
Xtap63 ref63 en63 enb63 bank7 vdd vss contact
Xtap64 ref64 en64 enb64 bank8 vdd vss contact
Xtap65 ref65 en65 enb65 bank8 vdd vss contact
Xtap66 ref66 en66 enb66 bank8 vdd vss contact
Xtap67 ref67 en67 enb67 bank8 vdd vss contact
Xtap68 ref68 en68 enb68 bank8 vdd vss contact
Xtap69 ref69 en69 enb69 bank8 vdd vss contact
Xtap70 ref70 en70 enb70 bank8 vdd vss contact
Xtap71 ref71 en71 enb71 bank8 vdd vss contact
Xtap72 ref72 en72 enb72 bank9 vdd vss contact
Xtap73 ref73 en73 enb73 bank9 vdd vss contact
Xtap74 ref74 en74 enb74 bank9 vdd vss contact
Xtap75 ref75 en75 enb75 bank9 vdd vss contact
Xtap76 ref76 en76 enb76 bank9 vdd vss contact
Xtap77 ref77 en77 enb77 bank9 vdd vss contact
Xtap78 ref78 en78 enb78 bank9 vdd vss contact
Xtap79 ref79 en79 enb79 bank9 vdd vss contact
Xtap80 ref80 en80 enb80 bank10 vdd vss contact
Xtap81 ref81 en81 enb81 bank10 vdd vss contact
Xtap82 ref82 en82 enb82 bank10 vdd vss contact
Xtap83 ref83 en83 enb83 bank10 vdd vss contact
Xtap84 ref84 en84 enb84 bank10 vdd vss contact
Xtap85 ref85 en85 enb85 bank10 vdd vss contact
Xtap86 ref86 en86 enb86 bank10 vdd vss contact
Xtap87 ref87 en87 enb87 bank10 vdd vss contact
Xtap88 ref88 en88 enb88 bank11 vdd vss contact
Xtap89 ref89 en89 enb89 bank11 vdd vss contact
Xtap90 ref90 en90 enb90 bank11 vdd vss contact
Xtap91 ref91 en91 enb91 bank11 vdd vss contact
Xtap92 ref92 en92 enb92 bank11 vdd vss contact
Xtap93 ref93 en93 enb93 bank11 vdd vss contact
Xtap94 ref94 en94 enb94 bank11 vdd vss contact
Xtap95 ref95 en95 enb95 bank11 vdd vss contact
Xtap96 ref96 en96 enb96 bank12 vdd vss contact
Xtap97 ref97 en97 enb97 bank12 vdd vss contact
Xtap98 ref98 en98 enb98 bank12 vdd vss contact
Xtap99 ref99 en99 enb99 bank12 vdd vss contact
Xtap100 ref100 en100 enb100 bank12 vdd vss contact
Xtap101 ref101 en101 enb101 bank12 vdd vss contact
Xtap102 ref102 en102 enb102 bank12 vdd vss contact
Xtap103 ref103 en103 enb103 bank12 vdd vss contact
Xtap104 ref104 en104 enb104 bank13 vdd vss contact
Xtap105 ref105 en105 enb105 bank13 vdd vss contact
Xtap106 ref106 en106 enb106 bank13 vdd vss contact
Xtap107 ref107 en107 enb107 bank13 vdd vss contact
Xtap108 ref108 en108 enb108 bank13 vdd vss contact
Xtap109 ref109 en109 enb109 bank13 vdd vss contact
Xtap110 ref110 en110 enb110 bank13 vdd vss contact
Xtap111 ref111 en111 enb111 bank13 vdd vss contact
Xtap112 ref112 en112 enb112 bank14 vdd vss contact
Xtap113 ref113 en113 enb113 bank14 vdd vss contact
Xtap114 ref114 en114 enb114 bank14 vdd vss contact
Xtap115 ref115 en115 enb115 bank14 vdd vss contact
Xtap116 ref116 en116 enb116 bank14 vdd vss contact
Xtap117 ref117 en117 enb117 bank14 vdd vss contact
Xtap118 ref118 en118 enb118 bank14 vdd vss contact
Xtap119 ref119 en119 enb119 bank14 vdd vss contact
Xtap120 ref120 en120 enb120 bank15 vdd vss contact
Xtap121 ref121 en121 enb121 bank15 vdd vss contact
Xtap122 ref122 en122 enb122 bank15 vdd vss contact
Xtap123 ref123 en123 enb123 bank15 vdd vss contact
Xtap124 ref124 en124 enb124 bank15 vdd vss contact
Xtap125 ref125 en125 enb125 bank15 vdd vss contact
Xtap126 ref126 en126 enb126 bank15 vdd vss contact
Xtap127 ref127 en127 enb127 bank15 vdd vss contact
Rroute0 bank0 out 'rk*100'
Rroute1 bank1 out 'rk*100'
Rroute2 bank2 out 'rk*100'
Rroute3 bank3 out 'rk*100'
Rroute4 bank4 out 'rk*100'
Rroute5 bank5 out 'rk*100'
Rroute6 bank6 out 'rk*100'
Rroute7 bank7 out 'rk*100'
Rroute8 bank8 out 'rk*100'
Rroute9 bank9 out 'rk*100'
Rroute10 bank10 out 'rk*100'
Rroute11 bank11 out 'rk*100'
Rroute12 bank12 out 'rk*100'
Rroute13 bank13 out 'rk*100'
Rroute14 bank14 out 'rk*100'
Rroute15 bank15 out 'rk*100'
.ends sys_rdac_matrix_128
