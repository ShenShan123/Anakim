* Anakim sensorhub direct, 104 paths. See docs/modules.md.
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

.subckt predecode vin r0 r1 r2 r3 r4 r5 r6 r7 r8 r9 r10 r11 r12 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(103,floor(104*v(vin,vss)/vd+0.001))*vd/104'
Erow row vss vol='floor(13*v(word,vss)/vd+0.001)*vd/13'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Er3 ur3 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-3))'
Xr3 ur3 r3 vdd vss hd_buf_1
Er4 ur4 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-4))'
Xr4 ur4 r4 vdd vss hd_buf_1
Er5 ur5 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-5))'
Xr5 ur5 r5 vdd vss hd_buf_1
Er6 ur6 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-6))'
Xr6 ur6 r6 vdd vss hd_buf_1
Er7 ur7 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-7))'
Xr7 ur7 r7 vdd vss hd_buf_1
Er8 ur8 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-8))'
Xr8 ur8 r8 vdd vss hd_buf_1
Er9 ur9 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-9))'
Xr9 ur9 r9 vdd vss hd_buf_1
Er10 ur10 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-10))'
Xr10 ur10 r10 vdd vss hd_buf_1
Er11 ur11 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-11))'
Xr11 ur11 r11 vdd vss hd_buf_1
Er12 ur12 vss vol='vd*max(0,1-abs(13*v(row,vss)/vd-12))'
Xr12 ur12 r12 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,1-abs(104*v(col,vss)/vd-7))'
Xc7 uc7 c7 vdd vss hd_buf_1
.ends predecode

.subckt selectunit row col en enb vdd vss
Xmatch row col enb vdd vss hd_nand2_1
Xbar enb en vdd vss hd_inv_1
.ends selectunit

.subckt isolate inp inm en enb yp ym vdd vss
${prefix}pbn yp en inp vss ${nmos} ${width}
${prefix}pbp yp enb inp vdd ${pmos} ${mir}
${prefix}mbn ym en inm vss ${nmos} ${width}
${prefix}mbp ym enb inm vdd ${pmos} ${mir}
.ends isolate

.subckt instrument p m out vdd vss
Eread drive vss vol='min(v(vdd,vss),max(0,0.5*v(vdd,vss)+1.5*v(p,m)))'
Rout drive out 'rk*100'
Rlp p vss 10meg
Rlm m vss 10meg
.ends instrument

.subckt bank_sensorhub_direct_104 vin out vdd vss
Xdecode vin r0 r1 r2 r3 r4 r5 r6 r7 r8 r9 r10 r11 r12 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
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
Rpa0 vdd p0 'rk*1k*(3-2*0/104)'
Rpb0 p0 vss 'rk*1k*(1+2*0/104)'
Rma0 vdd m0 'rk*2k'
Rmb0 m0 vss 'rk*2k'
Xroute0 p0 m0 en0 enb0 p m vdd vss isolate
Rpa1 vdd p1 'rk*1k*(3-2*1/104)'
Rpb1 p1 vss 'rk*1k*(1+2*1/104)'
Rma1 vdd m1 'rk*2k'
Rmb1 m1 vss 'rk*2k'
Xroute1 p1 m1 en1 enb1 p m vdd vss isolate
Rpa2 vdd p2 'rk*1k*(3-2*2/104)'
Rpb2 p2 vss 'rk*1k*(1+2*2/104)'
Rma2 vdd m2 'rk*2k'
Rmb2 m2 vss 'rk*2k'
Xroute2 p2 m2 en2 enb2 p m vdd vss isolate
Rpa3 vdd p3 'rk*1k*(3-2*3/104)'
Rpb3 p3 vss 'rk*1k*(1+2*3/104)'
Rma3 vdd m3 'rk*2k'
Rmb3 m3 vss 'rk*2k'
Xroute3 p3 m3 en3 enb3 p m vdd vss isolate
Rpa4 vdd p4 'rk*1k*(3-2*4/104)'
Rpb4 p4 vss 'rk*1k*(1+2*4/104)'
Rma4 vdd m4 'rk*2k'
Rmb4 m4 vss 'rk*2k'
Xroute4 p4 m4 en4 enb4 p m vdd vss isolate
Rpa5 vdd p5 'rk*1k*(3-2*5/104)'
Rpb5 p5 vss 'rk*1k*(1+2*5/104)'
Rma5 vdd m5 'rk*2k'
Rmb5 m5 vss 'rk*2k'
Xroute5 p5 m5 en5 enb5 p m vdd vss isolate
Rpa6 vdd p6 'rk*1k*(3-2*6/104)'
Rpb6 p6 vss 'rk*1k*(1+2*6/104)'
Rma6 vdd m6 'rk*2k'
Rmb6 m6 vss 'rk*2k'
Xroute6 p6 m6 en6 enb6 p m vdd vss isolate
Rpa7 vdd p7 'rk*1k*(3-2*7/104)'
Rpb7 p7 vss 'rk*1k*(1+2*7/104)'
Rma7 vdd m7 'rk*2k'
Rmb7 m7 vss 'rk*2k'
Xroute7 p7 m7 en7 enb7 p m vdd vss isolate
Rpa8 vdd p8 'rk*1k*(3-2*8/104)'
Rpb8 p8 vss 'rk*1k*(1+2*8/104)'
Rma8 vdd m8 'rk*2k'
Rmb8 m8 vss 'rk*2k'
Xroute8 p8 m8 en8 enb8 p m vdd vss isolate
Rpa9 vdd p9 'rk*1k*(3-2*9/104)'
Rpb9 p9 vss 'rk*1k*(1+2*9/104)'
Rma9 vdd m9 'rk*2k'
Rmb9 m9 vss 'rk*2k'
Xroute9 p9 m9 en9 enb9 p m vdd vss isolate
Rpa10 vdd p10 'rk*1k*(3-2*10/104)'
Rpb10 p10 vss 'rk*1k*(1+2*10/104)'
Rma10 vdd m10 'rk*2k'
Rmb10 m10 vss 'rk*2k'
Xroute10 p10 m10 en10 enb10 p m vdd vss isolate
Rpa11 vdd p11 'rk*1k*(3-2*11/104)'
Rpb11 p11 vss 'rk*1k*(1+2*11/104)'
Rma11 vdd m11 'rk*2k'
Rmb11 m11 vss 'rk*2k'
Xroute11 p11 m11 en11 enb11 p m vdd vss isolate
Rpa12 vdd p12 'rk*1k*(3-2*12/104)'
Rpb12 p12 vss 'rk*1k*(1+2*12/104)'
Rma12 vdd m12 'rk*2k'
Rmb12 m12 vss 'rk*2k'
Xroute12 p12 m12 en12 enb12 p m vdd vss isolate
Rpa13 vdd p13 'rk*1k*(3-2*13/104)'
Rpb13 p13 vss 'rk*1k*(1+2*13/104)'
Rma13 vdd m13 'rk*2k'
Rmb13 m13 vss 'rk*2k'
Xroute13 p13 m13 en13 enb13 p m vdd vss isolate
Rpa14 vdd p14 'rk*1k*(3-2*14/104)'
Rpb14 p14 vss 'rk*1k*(1+2*14/104)'
Rma14 vdd m14 'rk*2k'
Rmb14 m14 vss 'rk*2k'
Xroute14 p14 m14 en14 enb14 p m vdd vss isolate
Rpa15 vdd p15 'rk*1k*(3-2*15/104)'
Rpb15 p15 vss 'rk*1k*(1+2*15/104)'
Rma15 vdd m15 'rk*2k'
Rmb15 m15 vss 'rk*2k'
Xroute15 p15 m15 en15 enb15 p m vdd vss isolate
Rpa16 vdd p16 'rk*1k*(3-2*16/104)'
Rpb16 p16 vss 'rk*1k*(1+2*16/104)'
Rma16 vdd m16 'rk*2k'
Rmb16 m16 vss 'rk*2k'
Xroute16 p16 m16 en16 enb16 p m vdd vss isolate
Rpa17 vdd p17 'rk*1k*(3-2*17/104)'
Rpb17 p17 vss 'rk*1k*(1+2*17/104)'
Rma17 vdd m17 'rk*2k'
Rmb17 m17 vss 'rk*2k'
Xroute17 p17 m17 en17 enb17 p m vdd vss isolate
Rpa18 vdd p18 'rk*1k*(3-2*18/104)'
Rpb18 p18 vss 'rk*1k*(1+2*18/104)'
Rma18 vdd m18 'rk*2k'
Rmb18 m18 vss 'rk*2k'
Xroute18 p18 m18 en18 enb18 p m vdd vss isolate
Rpa19 vdd p19 'rk*1k*(3-2*19/104)'
Rpb19 p19 vss 'rk*1k*(1+2*19/104)'
Rma19 vdd m19 'rk*2k'
Rmb19 m19 vss 'rk*2k'
Xroute19 p19 m19 en19 enb19 p m vdd vss isolate
Rpa20 vdd p20 'rk*1k*(3-2*20/104)'
Rpb20 p20 vss 'rk*1k*(1+2*20/104)'
Rma20 vdd m20 'rk*2k'
Rmb20 m20 vss 'rk*2k'
Xroute20 p20 m20 en20 enb20 p m vdd vss isolate
Rpa21 vdd p21 'rk*1k*(3-2*21/104)'
Rpb21 p21 vss 'rk*1k*(1+2*21/104)'
Rma21 vdd m21 'rk*2k'
Rmb21 m21 vss 'rk*2k'
Xroute21 p21 m21 en21 enb21 p m vdd vss isolate
Rpa22 vdd p22 'rk*1k*(3-2*22/104)'
Rpb22 p22 vss 'rk*1k*(1+2*22/104)'
Rma22 vdd m22 'rk*2k'
Rmb22 m22 vss 'rk*2k'
Xroute22 p22 m22 en22 enb22 p m vdd vss isolate
Rpa23 vdd p23 'rk*1k*(3-2*23/104)'
Rpb23 p23 vss 'rk*1k*(1+2*23/104)'
Rma23 vdd m23 'rk*2k'
Rmb23 m23 vss 'rk*2k'
Xroute23 p23 m23 en23 enb23 p m vdd vss isolate
Rpa24 vdd p24 'rk*1k*(3-2*24/104)'
Rpb24 p24 vss 'rk*1k*(1+2*24/104)'
Rma24 vdd m24 'rk*2k'
Rmb24 m24 vss 'rk*2k'
Xroute24 p24 m24 en24 enb24 p m vdd vss isolate
Rpa25 vdd p25 'rk*1k*(3-2*25/104)'
Rpb25 p25 vss 'rk*1k*(1+2*25/104)'
Rma25 vdd m25 'rk*2k'
Rmb25 m25 vss 'rk*2k'
Xroute25 p25 m25 en25 enb25 p m vdd vss isolate
Rpa26 vdd p26 'rk*1k*(3-2*26/104)'
Rpb26 p26 vss 'rk*1k*(1+2*26/104)'
Rma26 vdd m26 'rk*2k'
Rmb26 m26 vss 'rk*2k'
Xroute26 p26 m26 en26 enb26 p m vdd vss isolate
Rpa27 vdd p27 'rk*1k*(3-2*27/104)'
Rpb27 p27 vss 'rk*1k*(1+2*27/104)'
Rma27 vdd m27 'rk*2k'
Rmb27 m27 vss 'rk*2k'
Xroute27 p27 m27 en27 enb27 p m vdd vss isolate
Rpa28 vdd p28 'rk*1k*(3-2*28/104)'
Rpb28 p28 vss 'rk*1k*(1+2*28/104)'
Rma28 vdd m28 'rk*2k'
Rmb28 m28 vss 'rk*2k'
Xroute28 p28 m28 en28 enb28 p m vdd vss isolate
Rpa29 vdd p29 'rk*1k*(3-2*29/104)'
Rpb29 p29 vss 'rk*1k*(1+2*29/104)'
Rma29 vdd m29 'rk*2k'
Rmb29 m29 vss 'rk*2k'
Xroute29 p29 m29 en29 enb29 p m vdd vss isolate
Rpa30 vdd p30 'rk*1k*(3-2*30/104)'
Rpb30 p30 vss 'rk*1k*(1+2*30/104)'
Rma30 vdd m30 'rk*2k'
Rmb30 m30 vss 'rk*2k'
Xroute30 p30 m30 en30 enb30 p m vdd vss isolate
Rpa31 vdd p31 'rk*1k*(3-2*31/104)'
Rpb31 p31 vss 'rk*1k*(1+2*31/104)'
Rma31 vdd m31 'rk*2k'
Rmb31 m31 vss 'rk*2k'
Xroute31 p31 m31 en31 enb31 p m vdd vss isolate
Rpa32 vdd p32 'rk*1k*(3-2*32/104)'
Rpb32 p32 vss 'rk*1k*(1+2*32/104)'
Rma32 vdd m32 'rk*2k'
Rmb32 m32 vss 'rk*2k'
Xroute32 p32 m32 en32 enb32 p m vdd vss isolate
Rpa33 vdd p33 'rk*1k*(3-2*33/104)'
Rpb33 p33 vss 'rk*1k*(1+2*33/104)'
Rma33 vdd m33 'rk*2k'
Rmb33 m33 vss 'rk*2k'
Xroute33 p33 m33 en33 enb33 p m vdd vss isolate
Rpa34 vdd p34 'rk*1k*(3-2*34/104)'
Rpb34 p34 vss 'rk*1k*(1+2*34/104)'
Rma34 vdd m34 'rk*2k'
Rmb34 m34 vss 'rk*2k'
Xroute34 p34 m34 en34 enb34 p m vdd vss isolate
Rpa35 vdd p35 'rk*1k*(3-2*35/104)'
Rpb35 p35 vss 'rk*1k*(1+2*35/104)'
Rma35 vdd m35 'rk*2k'
Rmb35 m35 vss 'rk*2k'
Xroute35 p35 m35 en35 enb35 p m vdd vss isolate
Rpa36 vdd p36 'rk*1k*(3-2*36/104)'
Rpb36 p36 vss 'rk*1k*(1+2*36/104)'
Rma36 vdd m36 'rk*2k'
Rmb36 m36 vss 'rk*2k'
Xroute36 p36 m36 en36 enb36 p m vdd vss isolate
Rpa37 vdd p37 'rk*1k*(3-2*37/104)'
Rpb37 p37 vss 'rk*1k*(1+2*37/104)'
Rma37 vdd m37 'rk*2k'
Rmb37 m37 vss 'rk*2k'
Xroute37 p37 m37 en37 enb37 p m vdd vss isolate
Rpa38 vdd p38 'rk*1k*(3-2*38/104)'
Rpb38 p38 vss 'rk*1k*(1+2*38/104)'
Rma38 vdd m38 'rk*2k'
Rmb38 m38 vss 'rk*2k'
Xroute38 p38 m38 en38 enb38 p m vdd vss isolate
Rpa39 vdd p39 'rk*1k*(3-2*39/104)'
Rpb39 p39 vss 'rk*1k*(1+2*39/104)'
Rma39 vdd m39 'rk*2k'
Rmb39 m39 vss 'rk*2k'
Xroute39 p39 m39 en39 enb39 p m vdd vss isolate
Rpa40 vdd p40 'rk*1k*(3-2*40/104)'
Rpb40 p40 vss 'rk*1k*(1+2*40/104)'
Rma40 vdd m40 'rk*2k'
Rmb40 m40 vss 'rk*2k'
Xroute40 p40 m40 en40 enb40 p m vdd vss isolate
Rpa41 vdd p41 'rk*1k*(3-2*41/104)'
Rpb41 p41 vss 'rk*1k*(1+2*41/104)'
Rma41 vdd m41 'rk*2k'
Rmb41 m41 vss 'rk*2k'
Xroute41 p41 m41 en41 enb41 p m vdd vss isolate
Rpa42 vdd p42 'rk*1k*(3-2*42/104)'
Rpb42 p42 vss 'rk*1k*(1+2*42/104)'
Rma42 vdd m42 'rk*2k'
Rmb42 m42 vss 'rk*2k'
Xroute42 p42 m42 en42 enb42 p m vdd vss isolate
Rpa43 vdd p43 'rk*1k*(3-2*43/104)'
Rpb43 p43 vss 'rk*1k*(1+2*43/104)'
Rma43 vdd m43 'rk*2k'
Rmb43 m43 vss 'rk*2k'
Xroute43 p43 m43 en43 enb43 p m vdd vss isolate
Rpa44 vdd p44 'rk*1k*(3-2*44/104)'
Rpb44 p44 vss 'rk*1k*(1+2*44/104)'
Rma44 vdd m44 'rk*2k'
Rmb44 m44 vss 'rk*2k'
Xroute44 p44 m44 en44 enb44 p m vdd vss isolate
Rpa45 vdd p45 'rk*1k*(3-2*45/104)'
Rpb45 p45 vss 'rk*1k*(1+2*45/104)'
Rma45 vdd m45 'rk*2k'
Rmb45 m45 vss 'rk*2k'
Xroute45 p45 m45 en45 enb45 p m vdd vss isolate
Rpa46 vdd p46 'rk*1k*(3-2*46/104)'
Rpb46 p46 vss 'rk*1k*(1+2*46/104)'
Rma46 vdd m46 'rk*2k'
Rmb46 m46 vss 'rk*2k'
Xroute46 p46 m46 en46 enb46 p m vdd vss isolate
Rpa47 vdd p47 'rk*1k*(3-2*47/104)'
Rpb47 p47 vss 'rk*1k*(1+2*47/104)'
Rma47 vdd m47 'rk*2k'
Rmb47 m47 vss 'rk*2k'
Xroute47 p47 m47 en47 enb47 p m vdd vss isolate
Rpa48 vdd p48 'rk*1k*(3-2*48/104)'
Rpb48 p48 vss 'rk*1k*(1+2*48/104)'
Rma48 vdd m48 'rk*2k'
Rmb48 m48 vss 'rk*2k'
Xroute48 p48 m48 en48 enb48 p m vdd vss isolate
Rpa49 vdd p49 'rk*1k*(3-2*49/104)'
Rpb49 p49 vss 'rk*1k*(1+2*49/104)'
Rma49 vdd m49 'rk*2k'
Rmb49 m49 vss 'rk*2k'
Xroute49 p49 m49 en49 enb49 p m vdd vss isolate
Rpa50 vdd p50 'rk*1k*(3-2*50/104)'
Rpb50 p50 vss 'rk*1k*(1+2*50/104)'
Rma50 vdd m50 'rk*2k'
Rmb50 m50 vss 'rk*2k'
Xroute50 p50 m50 en50 enb50 p m vdd vss isolate
Rpa51 vdd p51 'rk*1k*(3-2*51/104)'
Rpb51 p51 vss 'rk*1k*(1+2*51/104)'
Rma51 vdd m51 'rk*2k'
Rmb51 m51 vss 'rk*2k'
Xroute51 p51 m51 en51 enb51 p m vdd vss isolate
Rpa52 vdd p52 'rk*1k*(3-2*52/104)'
Rpb52 p52 vss 'rk*1k*(1+2*52/104)'
Rma52 vdd m52 'rk*2k'
Rmb52 m52 vss 'rk*2k'
Xroute52 p52 m52 en52 enb52 p m vdd vss isolate
Rpa53 vdd p53 'rk*1k*(3-2*53/104)'
Rpb53 p53 vss 'rk*1k*(1+2*53/104)'
Rma53 vdd m53 'rk*2k'
Rmb53 m53 vss 'rk*2k'
Xroute53 p53 m53 en53 enb53 p m vdd vss isolate
Rpa54 vdd p54 'rk*1k*(3-2*54/104)'
Rpb54 p54 vss 'rk*1k*(1+2*54/104)'
Rma54 vdd m54 'rk*2k'
Rmb54 m54 vss 'rk*2k'
Xroute54 p54 m54 en54 enb54 p m vdd vss isolate
Rpa55 vdd p55 'rk*1k*(3-2*55/104)'
Rpb55 p55 vss 'rk*1k*(1+2*55/104)'
Rma55 vdd m55 'rk*2k'
Rmb55 m55 vss 'rk*2k'
Xroute55 p55 m55 en55 enb55 p m vdd vss isolate
Rpa56 vdd p56 'rk*1k*(3-2*56/104)'
Rpb56 p56 vss 'rk*1k*(1+2*56/104)'
Rma56 vdd m56 'rk*2k'
Rmb56 m56 vss 'rk*2k'
Xroute56 p56 m56 en56 enb56 p m vdd vss isolate
Rpa57 vdd p57 'rk*1k*(3-2*57/104)'
Rpb57 p57 vss 'rk*1k*(1+2*57/104)'
Rma57 vdd m57 'rk*2k'
Rmb57 m57 vss 'rk*2k'
Xroute57 p57 m57 en57 enb57 p m vdd vss isolate
Rpa58 vdd p58 'rk*1k*(3-2*58/104)'
Rpb58 p58 vss 'rk*1k*(1+2*58/104)'
Rma58 vdd m58 'rk*2k'
Rmb58 m58 vss 'rk*2k'
Xroute58 p58 m58 en58 enb58 p m vdd vss isolate
Rpa59 vdd p59 'rk*1k*(3-2*59/104)'
Rpb59 p59 vss 'rk*1k*(1+2*59/104)'
Rma59 vdd m59 'rk*2k'
Rmb59 m59 vss 'rk*2k'
Xroute59 p59 m59 en59 enb59 p m vdd vss isolate
Rpa60 vdd p60 'rk*1k*(3-2*60/104)'
Rpb60 p60 vss 'rk*1k*(1+2*60/104)'
Rma60 vdd m60 'rk*2k'
Rmb60 m60 vss 'rk*2k'
Xroute60 p60 m60 en60 enb60 p m vdd vss isolate
Rpa61 vdd p61 'rk*1k*(3-2*61/104)'
Rpb61 p61 vss 'rk*1k*(1+2*61/104)'
Rma61 vdd m61 'rk*2k'
Rmb61 m61 vss 'rk*2k'
Xroute61 p61 m61 en61 enb61 p m vdd vss isolate
Rpa62 vdd p62 'rk*1k*(3-2*62/104)'
Rpb62 p62 vss 'rk*1k*(1+2*62/104)'
Rma62 vdd m62 'rk*2k'
Rmb62 m62 vss 'rk*2k'
Xroute62 p62 m62 en62 enb62 p m vdd vss isolate
Rpa63 vdd p63 'rk*1k*(3-2*63/104)'
Rpb63 p63 vss 'rk*1k*(1+2*63/104)'
Rma63 vdd m63 'rk*2k'
Rmb63 m63 vss 'rk*2k'
Xroute63 p63 m63 en63 enb63 p m vdd vss isolate
Rpa64 vdd p64 'rk*1k*(3-2*64/104)'
Rpb64 p64 vss 'rk*1k*(1+2*64/104)'
Rma64 vdd m64 'rk*2k'
Rmb64 m64 vss 'rk*2k'
Xroute64 p64 m64 en64 enb64 p m vdd vss isolate
Rpa65 vdd p65 'rk*1k*(3-2*65/104)'
Rpb65 p65 vss 'rk*1k*(1+2*65/104)'
Rma65 vdd m65 'rk*2k'
Rmb65 m65 vss 'rk*2k'
Xroute65 p65 m65 en65 enb65 p m vdd vss isolate
Rpa66 vdd p66 'rk*1k*(3-2*66/104)'
Rpb66 p66 vss 'rk*1k*(1+2*66/104)'
Rma66 vdd m66 'rk*2k'
Rmb66 m66 vss 'rk*2k'
Xroute66 p66 m66 en66 enb66 p m vdd vss isolate
Rpa67 vdd p67 'rk*1k*(3-2*67/104)'
Rpb67 p67 vss 'rk*1k*(1+2*67/104)'
Rma67 vdd m67 'rk*2k'
Rmb67 m67 vss 'rk*2k'
Xroute67 p67 m67 en67 enb67 p m vdd vss isolate
Rpa68 vdd p68 'rk*1k*(3-2*68/104)'
Rpb68 p68 vss 'rk*1k*(1+2*68/104)'
Rma68 vdd m68 'rk*2k'
Rmb68 m68 vss 'rk*2k'
Xroute68 p68 m68 en68 enb68 p m vdd vss isolate
Rpa69 vdd p69 'rk*1k*(3-2*69/104)'
Rpb69 p69 vss 'rk*1k*(1+2*69/104)'
Rma69 vdd m69 'rk*2k'
Rmb69 m69 vss 'rk*2k'
Xroute69 p69 m69 en69 enb69 p m vdd vss isolate
Rpa70 vdd p70 'rk*1k*(3-2*70/104)'
Rpb70 p70 vss 'rk*1k*(1+2*70/104)'
Rma70 vdd m70 'rk*2k'
Rmb70 m70 vss 'rk*2k'
Xroute70 p70 m70 en70 enb70 p m vdd vss isolate
Rpa71 vdd p71 'rk*1k*(3-2*71/104)'
Rpb71 p71 vss 'rk*1k*(1+2*71/104)'
Rma71 vdd m71 'rk*2k'
Rmb71 m71 vss 'rk*2k'
Xroute71 p71 m71 en71 enb71 p m vdd vss isolate
Rpa72 vdd p72 'rk*1k*(3-2*72/104)'
Rpb72 p72 vss 'rk*1k*(1+2*72/104)'
Rma72 vdd m72 'rk*2k'
Rmb72 m72 vss 'rk*2k'
Xroute72 p72 m72 en72 enb72 p m vdd vss isolate
Rpa73 vdd p73 'rk*1k*(3-2*73/104)'
Rpb73 p73 vss 'rk*1k*(1+2*73/104)'
Rma73 vdd m73 'rk*2k'
Rmb73 m73 vss 'rk*2k'
Xroute73 p73 m73 en73 enb73 p m vdd vss isolate
Rpa74 vdd p74 'rk*1k*(3-2*74/104)'
Rpb74 p74 vss 'rk*1k*(1+2*74/104)'
Rma74 vdd m74 'rk*2k'
Rmb74 m74 vss 'rk*2k'
Xroute74 p74 m74 en74 enb74 p m vdd vss isolate
Rpa75 vdd p75 'rk*1k*(3-2*75/104)'
Rpb75 p75 vss 'rk*1k*(1+2*75/104)'
Rma75 vdd m75 'rk*2k'
Rmb75 m75 vss 'rk*2k'
Xroute75 p75 m75 en75 enb75 p m vdd vss isolate
Rpa76 vdd p76 'rk*1k*(3-2*76/104)'
Rpb76 p76 vss 'rk*1k*(1+2*76/104)'
Rma76 vdd m76 'rk*2k'
Rmb76 m76 vss 'rk*2k'
Xroute76 p76 m76 en76 enb76 p m vdd vss isolate
Rpa77 vdd p77 'rk*1k*(3-2*77/104)'
Rpb77 p77 vss 'rk*1k*(1+2*77/104)'
Rma77 vdd m77 'rk*2k'
Rmb77 m77 vss 'rk*2k'
Xroute77 p77 m77 en77 enb77 p m vdd vss isolate
Rpa78 vdd p78 'rk*1k*(3-2*78/104)'
Rpb78 p78 vss 'rk*1k*(1+2*78/104)'
Rma78 vdd m78 'rk*2k'
Rmb78 m78 vss 'rk*2k'
Xroute78 p78 m78 en78 enb78 p m vdd vss isolate
Rpa79 vdd p79 'rk*1k*(3-2*79/104)'
Rpb79 p79 vss 'rk*1k*(1+2*79/104)'
Rma79 vdd m79 'rk*2k'
Rmb79 m79 vss 'rk*2k'
Xroute79 p79 m79 en79 enb79 p m vdd vss isolate
Rpa80 vdd p80 'rk*1k*(3-2*80/104)'
Rpb80 p80 vss 'rk*1k*(1+2*80/104)'
Rma80 vdd m80 'rk*2k'
Rmb80 m80 vss 'rk*2k'
Xroute80 p80 m80 en80 enb80 p m vdd vss isolate
Rpa81 vdd p81 'rk*1k*(3-2*81/104)'
Rpb81 p81 vss 'rk*1k*(1+2*81/104)'
Rma81 vdd m81 'rk*2k'
Rmb81 m81 vss 'rk*2k'
Xroute81 p81 m81 en81 enb81 p m vdd vss isolate
Rpa82 vdd p82 'rk*1k*(3-2*82/104)'
Rpb82 p82 vss 'rk*1k*(1+2*82/104)'
Rma82 vdd m82 'rk*2k'
Rmb82 m82 vss 'rk*2k'
Xroute82 p82 m82 en82 enb82 p m vdd vss isolate
Rpa83 vdd p83 'rk*1k*(3-2*83/104)'
Rpb83 p83 vss 'rk*1k*(1+2*83/104)'
Rma83 vdd m83 'rk*2k'
Rmb83 m83 vss 'rk*2k'
Xroute83 p83 m83 en83 enb83 p m vdd vss isolate
Rpa84 vdd p84 'rk*1k*(3-2*84/104)'
Rpb84 p84 vss 'rk*1k*(1+2*84/104)'
Rma84 vdd m84 'rk*2k'
Rmb84 m84 vss 'rk*2k'
Xroute84 p84 m84 en84 enb84 p m vdd vss isolate
Rpa85 vdd p85 'rk*1k*(3-2*85/104)'
Rpb85 p85 vss 'rk*1k*(1+2*85/104)'
Rma85 vdd m85 'rk*2k'
Rmb85 m85 vss 'rk*2k'
Xroute85 p85 m85 en85 enb85 p m vdd vss isolate
Rpa86 vdd p86 'rk*1k*(3-2*86/104)'
Rpb86 p86 vss 'rk*1k*(1+2*86/104)'
Rma86 vdd m86 'rk*2k'
Rmb86 m86 vss 'rk*2k'
Xroute86 p86 m86 en86 enb86 p m vdd vss isolate
Rpa87 vdd p87 'rk*1k*(3-2*87/104)'
Rpb87 p87 vss 'rk*1k*(1+2*87/104)'
Rma87 vdd m87 'rk*2k'
Rmb87 m87 vss 'rk*2k'
Xroute87 p87 m87 en87 enb87 p m vdd vss isolate
Rpa88 vdd p88 'rk*1k*(3-2*88/104)'
Rpb88 p88 vss 'rk*1k*(1+2*88/104)'
Rma88 vdd m88 'rk*2k'
Rmb88 m88 vss 'rk*2k'
Xroute88 p88 m88 en88 enb88 p m vdd vss isolate
Rpa89 vdd p89 'rk*1k*(3-2*89/104)'
Rpb89 p89 vss 'rk*1k*(1+2*89/104)'
Rma89 vdd m89 'rk*2k'
Rmb89 m89 vss 'rk*2k'
Xroute89 p89 m89 en89 enb89 p m vdd vss isolate
Rpa90 vdd p90 'rk*1k*(3-2*90/104)'
Rpb90 p90 vss 'rk*1k*(1+2*90/104)'
Rma90 vdd m90 'rk*2k'
Rmb90 m90 vss 'rk*2k'
Xroute90 p90 m90 en90 enb90 p m vdd vss isolate
Rpa91 vdd p91 'rk*1k*(3-2*91/104)'
Rpb91 p91 vss 'rk*1k*(1+2*91/104)'
Rma91 vdd m91 'rk*2k'
Rmb91 m91 vss 'rk*2k'
Xroute91 p91 m91 en91 enb91 p m vdd vss isolate
Rpa92 vdd p92 'rk*1k*(3-2*92/104)'
Rpb92 p92 vss 'rk*1k*(1+2*92/104)'
Rma92 vdd m92 'rk*2k'
Rmb92 m92 vss 'rk*2k'
Xroute92 p92 m92 en92 enb92 p m vdd vss isolate
Rpa93 vdd p93 'rk*1k*(3-2*93/104)'
Rpb93 p93 vss 'rk*1k*(1+2*93/104)'
Rma93 vdd m93 'rk*2k'
Rmb93 m93 vss 'rk*2k'
Xroute93 p93 m93 en93 enb93 p m vdd vss isolate
Rpa94 vdd p94 'rk*1k*(3-2*94/104)'
Rpb94 p94 vss 'rk*1k*(1+2*94/104)'
Rma94 vdd m94 'rk*2k'
Rmb94 m94 vss 'rk*2k'
Xroute94 p94 m94 en94 enb94 p m vdd vss isolate
Rpa95 vdd p95 'rk*1k*(3-2*95/104)'
Rpb95 p95 vss 'rk*1k*(1+2*95/104)'
Rma95 vdd m95 'rk*2k'
Rmb95 m95 vss 'rk*2k'
Xroute95 p95 m95 en95 enb95 p m vdd vss isolate
Rpa96 vdd p96 'rk*1k*(3-2*96/104)'
Rpb96 p96 vss 'rk*1k*(1+2*96/104)'
Rma96 vdd m96 'rk*2k'
Rmb96 m96 vss 'rk*2k'
Xroute96 p96 m96 en96 enb96 p m vdd vss isolate
Rpa97 vdd p97 'rk*1k*(3-2*97/104)'
Rpb97 p97 vss 'rk*1k*(1+2*97/104)'
Rma97 vdd m97 'rk*2k'
Rmb97 m97 vss 'rk*2k'
Xroute97 p97 m97 en97 enb97 p m vdd vss isolate
Rpa98 vdd p98 'rk*1k*(3-2*98/104)'
Rpb98 p98 vss 'rk*1k*(1+2*98/104)'
Rma98 vdd m98 'rk*2k'
Rmb98 m98 vss 'rk*2k'
Xroute98 p98 m98 en98 enb98 p m vdd vss isolate
Rpa99 vdd p99 'rk*1k*(3-2*99/104)'
Rpb99 p99 vss 'rk*1k*(1+2*99/104)'
Rma99 vdd m99 'rk*2k'
Rmb99 m99 vss 'rk*2k'
Xroute99 p99 m99 en99 enb99 p m vdd vss isolate
Rpa100 vdd p100 'rk*1k*(3-2*100/104)'
Rpb100 p100 vss 'rk*1k*(1+2*100/104)'
Rma100 vdd m100 'rk*2k'
Rmb100 m100 vss 'rk*2k'
Xroute100 p100 m100 en100 enb100 p m vdd vss isolate
Rpa101 vdd p101 'rk*1k*(3-2*101/104)'
Rpb101 p101 vss 'rk*1k*(1+2*101/104)'
Rma101 vdd m101 'rk*2k'
Rmb101 m101 vss 'rk*2k'
Xroute101 p101 m101 en101 enb101 p m vdd vss isolate
Rpa102 vdd p102 'rk*1k*(3-2*102/104)'
Rpb102 p102 vss 'rk*1k*(1+2*102/104)'
Rma102 vdd m102 'rk*2k'
Rmb102 m102 vss 'rk*2k'
Xroute102 p102 m102 en102 enb102 p m vdd vss isolate
Rpa103 vdd p103 'rk*1k*(3-2*103/104)'
Rpb103 p103 vss 'rk*1k*(1+2*103/104)'
Rma103 vdd m103 'rk*2k'
Rmb103 m103 vss 'rk*2k'
Xroute103 p103 m103 en103 enb103 p m vdd vss isolate
Xread p m out vdd vss instrument
.ends bank_sensorhub_direct_104
