* Anakim sensorhub guard, 64 paths. See docs/modules.md.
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

.subckt predecode vin r0 r1 r2 r3 r4 r5 r6 r7 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(63,floor(64*v(vin,vss)/vd+0.001))*vd/64'
Erow row vss vol='floor(8*v(word,vss)/vd+0.001)*vd/8'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Er3 ur3 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-3))'
Xr3 ur3 r3 vdd vss hd_buf_1
Er4 ur4 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-4))'
Xr4 ur4 r4 vdd vss hd_buf_1
Er5 ur5 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-5))'
Xr5 ur5 r5 vdd vss hd_buf_1
Er6 ur6 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-6))'
Xr6 ur6 r6 vdd vss hd_buf_1
Er7 ur7 vss vol='vd*max(0,1-abs(8*v(row,vss)/vd-7))'
Xr7 ur7 r7 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,1-abs(64*v(col,vss)/vd-7))'
Xc7 uc7 c7 vdd vss hd_buf_1
.ends predecode

.subckt selectunit row col en enb vdd vss
Xmatch row col enb vdd vss hd_nand2_1
Xbar enb en vdd vss hd_inv_1
.ends selectunit

.subckt isolate inp inm en enb yp ym vdd vss
${prefix}pan pmid en inp vss ${nmos} ${width}
${prefix}pap pmid enb inp vdd ${pmos} ${mir}
${prefix}pclamp pmid enb vss vss ${nmos} ${width}
${prefix}pbn yp en pmid vss ${nmos} ${width}
${prefix}pbp yp enb pmid vdd ${pmos} ${mir}
${prefix}man mmid en inm vss ${nmos} ${width}
${prefix}map mmid enb inm vdd ${pmos} ${mir}
${prefix}mclamp mmid enb vss vss ${nmos} ${width}
${prefix}mbn ym en mmid vss ${nmos} ${width}
${prefix}mbp ym enb mmid vdd ${pmos} ${mir}
.ends isolate

.subckt instrument p m out vdd vss
Eread drive vss vol='min(v(vdd,vss),max(0,0.5*v(vdd,vss)+1.5*v(p,m)))'
Rout drive out 'rk*100'
Rlp p vss 10meg
Rlm m vss 10meg
.ends instrument

.subckt sys_sensorhub_guard_64 vin out vdd vss
Xdecode vin r0 r1 r2 r3 r4 r5 r6 r7 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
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
Rpa0 vdd p0 'rk*1k*(3-2*0/64)'
Rpb0 p0 vss 'rk*1k*(1+2*0/64)'
Rma0 vdd m0 'rk*2k'
Rmb0 m0 vss 'rk*2k'
Xroute0 p0 m0 en0 enb0 p m vdd vss isolate
Rpa1 vdd p1 'rk*1k*(3-2*1/64)'
Rpb1 p1 vss 'rk*1k*(1+2*1/64)'
Rma1 vdd m1 'rk*2k'
Rmb1 m1 vss 'rk*2k'
Xroute1 p1 m1 en1 enb1 p m vdd vss isolate
Rpa2 vdd p2 'rk*1k*(3-2*2/64)'
Rpb2 p2 vss 'rk*1k*(1+2*2/64)'
Rma2 vdd m2 'rk*2k'
Rmb2 m2 vss 'rk*2k'
Xroute2 p2 m2 en2 enb2 p m vdd vss isolate
Rpa3 vdd p3 'rk*1k*(3-2*3/64)'
Rpb3 p3 vss 'rk*1k*(1+2*3/64)'
Rma3 vdd m3 'rk*2k'
Rmb3 m3 vss 'rk*2k'
Xroute3 p3 m3 en3 enb3 p m vdd vss isolate
Rpa4 vdd p4 'rk*1k*(3-2*4/64)'
Rpb4 p4 vss 'rk*1k*(1+2*4/64)'
Rma4 vdd m4 'rk*2k'
Rmb4 m4 vss 'rk*2k'
Xroute4 p4 m4 en4 enb4 p m vdd vss isolate
Rpa5 vdd p5 'rk*1k*(3-2*5/64)'
Rpb5 p5 vss 'rk*1k*(1+2*5/64)'
Rma5 vdd m5 'rk*2k'
Rmb5 m5 vss 'rk*2k'
Xroute5 p5 m5 en5 enb5 p m vdd vss isolate
Rpa6 vdd p6 'rk*1k*(3-2*6/64)'
Rpb6 p6 vss 'rk*1k*(1+2*6/64)'
Rma6 vdd m6 'rk*2k'
Rmb6 m6 vss 'rk*2k'
Xroute6 p6 m6 en6 enb6 p m vdd vss isolate
Rpa7 vdd p7 'rk*1k*(3-2*7/64)'
Rpb7 p7 vss 'rk*1k*(1+2*7/64)'
Rma7 vdd m7 'rk*2k'
Rmb7 m7 vss 'rk*2k'
Xroute7 p7 m7 en7 enb7 p m vdd vss isolate
Rpa8 vdd p8 'rk*1k*(3-2*8/64)'
Rpb8 p8 vss 'rk*1k*(1+2*8/64)'
Rma8 vdd m8 'rk*2k'
Rmb8 m8 vss 'rk*2k'
Xroute8 p8 m8 en8 enb8 p m vdd vss isolate
Rpa9 vdd p9 'rk*1k*(3-2*9/64)'
Rpb9 p9 vss 'rk*1k*(1+2*9/64)'
Rma9 vdd m9 'rk*2k'
Rmb9 m9 vss 'rk*2k'
Xroute9 p9 m9 en9 enb9 p m vdd vss isolate
Rpa10 vdd p10 'rk*1k*(3-2*10/64)'
Rpb10 p10 vss 'rk*1k*(1+2*10/64)'
Rma10 vdd m10 'rk*2k'
Rmb10 m10 vss 'rk*2k'
Xroute10 p10 m10 en10 enb10 p m vdd vss isolate
Rpa11 vdd p11 'rk*1k*(3-2*11/64)'
Rpb11 p11 vss 'rk*1k*(1+2*11/64)'
Rma11 vdd m11 'rk*2k'
Rmb11 m11 vss 'rk*2k'
Xroute11 p11 m11 en11 enb11 p m vdd vss isolate
Rpa12 vdd p12 'rk*1k*(3-2*12/64)'
Rpb12 p12 vss 'rk*1k*(1+2*12/64)'
Rma12 vdd m12 'rk*2k'
Rmb12 m12 vss 'rk*2k'
Xroute12 p12 m12 en12 enb12 p m vdd vss isolate
Rpa13 vdd p13 'rk*1k*(3-2*13/64)'
Rpb13 p13 vss 'rk*1k*(1+2*13/64)'
Rma13 vdd m13 'rk*2k'
Rmb13 m13 vss 'rk*2k'
Xroute13 p13 m13 en13 enb13 p m vdd vss isolate
Rpa14 vdd p14 'rk*1k*(3-2*14/64)'
Rpb14 p14 vss 'rk*1k*(1+2*14/64)'
Rma14 vdd m14 'rk*2k'
Rmb14 m14 vss 'rk*2k'
Xroute14 p14 m14 en14 enb14 p m vdd vss isolate
Rpa15 vdd p15 'rk*1k*(3-2*15/64)'
Rpb15 p15 vss 'rk*1k*(1+2*15/64)'
Rma15 vdd m15 'rk*2k'
Rmb15 m15 vss 'rk*2k'
Xroute15 p15 m15 en15 enb15 p m vdd vss isolate
Rpa16 vdd p16 'rk*1k*(3-2*16/64)'
Rpb16 p16 vss 'rk*1k*(1+2*16/64)'
Rma16 vdd m16 'rk*2k'
Rmb16 m16 vss 'rk*2k'
Xroute16 p16 m16 en16 enb16 p m vdd vss isolate
Rpa17 vdd p17 'rk*1k*(3-2*17/64)'
Rpb17 p17 vss 'rk*1k*(1+2*17/64)'
Rma17 vdd m17 'rk*2k'
Rmb17 m17 vss 'rk*2k'
Xroute17 p17 m17 en17 enb17 p m vdd vss isolate
Rpa18 vdd p18 'rk*1k*(3-2*18/64)'
Rpb18 p18 vss 'rk*1k*(1+2*18/64)'
Rma18 vdd m18 'rk*2k'
Rmb18 m18 vss 'rk*2k'
Xroute18 p18 m18 en18 enb18 p m vdd vss isolate
Rpa19 vdd p19 'rk*1k*(3-2*19/64)'
Rpb19 p19 vss 'rk*1k*(1+2*19/64)'
Rma19 vdd m19 'rk*2k'
Rmb19 m19 vss 'rk*2k'
Xroute19 p19 m19 en19 enb19 p m vdd vss isolate
Rpa20 vdd p20 'rk*1k*(3-2*20/64)'
Rpb20 p20 vss 'rk*1k*(1+2*20/64)'
Rma20 vdd m20 'rk*2k'
Rmb20 m20 vss 'rk*2k'
Xroute20 p20 m20 en20 enb20 p m vdd vss isolate
Rpa21 vdd p21 'rk*1k*(3-2*21/64)'
Rpb21 p21 vss 'rk*1k*(1+2*21/64)'
Rma21 vdd m21 'rk*2k'
Rmb21 m21 vss 'rk*2k'
Xroute21 p21 m21 en21 enb21 p m vdd vss isolate
Rpa22 vdd p22 'rk*1k*(3-2*22/64)'
Rpb22 p22 vss 'rk*1k*(1+2*22/64)'
Rma22 vdd m22 'rk*2k'
Rmb22 m22 vss 'rk*2k'
Xroute22 p22 m22 en22 enb22 p m vdd vss isolate
Rpa23 vdd p23 'rk*1k*(3-2*23/64)'
Rpb23 p23 vss 'rk*1k*(1+2*23/64)'
Rma23 vdd m23 'rk*2k'
Rmb23 m23 vss 'rk*2k'
Xroute23 p23 m23 en23 enb23 p m vdd vss isolate
Rpa24 vdd p24 'rk*1k*(3-2*24/64)'
Rpb24 p24 vss 'rk*1k*(1+2*24/64)'
Rma24 vdd m24 'rk*2k'
Rmb24 m24 vss 'rk*2k'
Xroute24 p24 m24 en24 enb24 p m vdd vss isolate
Rpa25 vdd p25 'rk*1k*(3-2*25/64)'
Rpb25 p25 vss 'rk*1k*(1+2*25/64)'
Rma25 vdd m25 'rk*2k'
Rmb25 m25 vss 'rk*2k'
Xroute25 p25 m25 en25 enb25 p m vdd vss isolate
Rpa26 vdd p26 'rk*1k*(3-2*26/64)'
Rpb26 p26 vss 'rk*1k*(1+2*26/64)'
Rma26 vdd m26 'rk*2k'
Rmb26 m26 vss 'rk*2k'
Xroute26 p26 m26 en26 enb26 p m vdd vss isolate
Rpa27 vdd p27 'rk*1k*(3-2*27/64)'
Rpb27 p27 vss 'rk*1k*(1+2*27/64)'
Rma27 vdd m27 'rk*2k'
Rmb27 m27 vss 'rk*2k'
Xroute27 p27 m27 en27 enb27 p m vdd vss isolate
Rpa28 vdd p28 'rk*1k*(3-2*28/64)'
Rpb28 p28 vss 'rk*1k*(1+2*28/64)'
Rma28 vdd m28 'rk*2k'
Rmb28 m28 vss 'rk*2k'
Xroute28 p28 m28 en28 enb28 p m vdd vss isolate
Rpa29 vdd p29 'rk*1k*(3-2*29/64)'
Rpb29 p29 vss 'rk*1k*(1+2*29/64)'
Rma29 vdd m29 'rk*2k'
Rmb29 m29 vss 'rk*2k'
Xroute29 p29 m29 en29 enb29 p m vdd vss isolate
Rpa30 vdd p30 'rk*1k*(3-2*30/64)'
Rpb30 p30 vss 'rk*1k*(1+2*30/64)'
Rma30 vdd m30 'rk*2k'
Rmb30 m30 vss 'rk*2k'
Xroute30 p30 m30 en30 enb30 p m vdd vss isolate
Rpa31 vdd p31 'rk*1k*(3-2*31/64)'
Rpb31 p31 vss 'rk*1k*(1+2*31/64)'
Rma31 vdd m31 'rk*2k'
Rmb31 m31 vss 'rk*2k'
Xroute31 p31 m31 en31 enb31 p m vdd vss isolate
Rpa32 vdd p32 'rk*1k*(3-2*32/64)'
Rpb32 p32 vss 'rk*1k*(1+2*32/64)'
Rma32 vdd m32 'rk*2k'
Rmb32 m32 vss 'rk*2k'
Xroute32 p32 m32 en32 enb32 p m vdd vss isolate
Rpa33 vdd p33 'rk*1k*(3-2*33/64)'
Rpb33 p33 vss 'rk*1k*(1+2*33/64)'
Rma33 vdd m33 'rk*2k'
Rmb33 m33 vss 'rk*2k'
Xroute33 p33 m33 en33 enb33 p m vdd vss isolate
Rpa34 vdd p34 'rk*1k*(3-2*34/64)'
Rpb34 p34 vss 'rk*1k*(1+2*34/64)'
Rma34 vdd m34 'rk*2k'
Rmb34 m34 vss 'rk*2k'
Xroute34 p34 m34 en34 enb34 p m vdd vss isolate
Rpa35 vdd p35 'rk*1k*(3-2*35/64)'
Rpb35 p35 vss 'rk*1k*(1+2*35/64)'
Rma35 vdd m35 'rk*2k'
Rmb35 m35 vss 'rk*2k'
Xroute35 p35 m35 en35 enb35 p m vdd vss isolate
Rpa36 vdd p36 'rk*1k*(3-2*36/64)'
Rpb36 p36 vss 'rk*1k*(1+2*36/64)'
Rma36 vdd m36 'rk*2k'
Rmb36 m36 vss 'rk*2k'
Xroute36 p36 m36 en36 enb36 p m vdd vss isolate
Rpa37 vdd p37 'rk*1k*(3-2*37/64)'
Rpb37 p37 vss 'rk*1k*(1+2*37/64)'
Rma37 vdd m37 'rk*2k'
Rmb37 m37 vss 'rk*2k'
Xroute37 p37 m37 en37 enb37 p m vdd vss isolate
Rpa38 vdd p38 'rk*1k*(3-2*38/64)'
Rpb38 p38 vss 'rk*1k*(1+2*38/64)'
Rma38 vdd m38 'rk*2k'
Rmb38 m38 vss 'rk*2k'
Xroute38 p38 m38 en38 enb38 p m vdd vss isolate
Rpa39 vdd p39 'rk*1k*(3-2*39/64)'
Rpb39 p39 vss 'rk*1k*(1+2*39/64)'
Rma39 vdd m39 'rk*2k'
Rmb39 m39 vss 'rk*2k'
Xroute39 p39 m39 en39 enb39 p m vdd vss isolate
Rpa40 vdd p40 'rk*1k*(3-2*40/64)'
Rpb40 p40 vss 'rk*1k*(1+2*40/64)'
Rma40 vdd m40 'rk*2k'
Rmb40 m40 vss 'rk*2k'
Xroute40 p40 m40 en40 enb40 p m vdd vss isolate
Rpa41 vdd p41 'rk*1k*(3-2*41/64)'
Rpb41 p41 vss 'rk*1k*(1+2*41/64)'
Rma41 vdd m41 'rk*2k'
Rmb41 m41 vss 'rk*2k'
Xroute41 p41 m41 en41 enb41 p m vdd vss isolate
Rpa42 vdd p42 'rk*1k*(3-2*42/64)'
Rpb42 p42 vss 'rk*1k*(1+2*42/64)'
Rma42 vdd m42 'rk*2k'
Rmb42 m42 vss 'rk*2k'
Xroute42 p42 m42 en42 enb42 p m vdd vss isolate
Rpa43 vdd p43 'rk*1k*(3-2*43/64)'
Rpb43 p43 vss 'rk*1k*(1+2*43/64)'
Rma43 vdd m43 'rk*2k'
Rmb43 m43 vss 'rk*2k'
Xroute43 p43 m43 en43 enb43 p m vdd vss isolate
Rpa44 vdd p44 'rk*1k*(3-2*44/64)'
Rpb44 p44 vss 'rk*1k*(1+2*44/64)'
Rma44 vdd m44 'rk*2k'
Rmb44 m44 vss 'rk*2k'
Xroute44 p44 m44 en44 enb44 p m vdd vss isolate
Rpa45 vdd p45 'rk*1k*(3-2*45/64)'
Rpb45 p45 vss 'rk*1k*(1+2*45/64)'
Rma45 vdd m45 'rk*2k'
Rmb45 m45 vss 'rk*2k'
Xroute45 p45 m45 en45 enb45 p m vdd vss isolate
Rpa46 vdd p46 'rk*1k*(3-2*46/64)'
Rpb46 p46 vss 'rk*1k*(1+2*46/64)'
Rma46 vdd m46 'rk*2k'
Rmb46 m46 vss 'rk*2k'
Xroute46 p46 m46 en46 enb46 p m vdd vss isolate
Rpa47 vdd p47 'rk*1k*(3-2*47/64)'
Rpb47 p47 vss 'rk*1k*(1+2*47/64)'
Rma47 vdd m47 'rk*2k'
Rmb47 m47 vss 'rk*2k'
Xroute47 p47 m47 en47 enb47 p m vdd vss isolate
Rpa48 vdd p48 'rk*1k*(3-2*48/64)'
Rpb48 p48 vss 'rk*1k*(1+2*48/64)'
Rma48 vdd m48 'rk*2k'
Rmb48 m48 vss 'rk*2k'
Xroute48 p48 m48 en48 enb48 p m vdd vss isolate
Rpa49 vdd p49 'rk*1k*(3-2*49/64)'
Rpb49 p49 vss 'rk*1k*(1+2*49/64)'
Rma49 vdd m49 'rk*2k'
Rmb49 m49 vss 'rk*2k'
Xroute49 p49 m49 en49 enb49 p m vdd vss isolate
Rpa50 vdd p50 'rk*1k*(3-2*50/64)'
Rpb50 p50 vss 'rk*1k*(1+2*50/64)'
Rma50 vdd m50 'rk*2k'
Rmb50 m50 vss 'rk*2k'
Xroute50 p50 m50 en50 enb50 p m vdd vss isolate
Rpa51 vdd p51 'rk*1k*(3-2*51/64)'
Rpb51 p51 vss 'rk*1k*(1+2*51/64)'
Rma51 vdd m51 'rk*2k'
Rmb51 m51 vss 'rk*2k'
Xroute51 p51 m51 en51 enb51 p m vdd vss isolate
Rpa52 vdd p52 'rk*1k*(3-2*52/64)'
Rpb52 p52 vss 'rk*1k*(1+2*52/64)'
Rma52 vdd m52 'rk*2k'
Rmb52 m52 vss 'rk*2k'
Xroute52 p52 m52 en52 enb52 p m vdd vss isolate
Rpa53 vdd p53 'rk*1k*(3-2*53/64)'
Rpb53 p53 vss 'rk*1k*(1+2*53/64)'
Rma53 vdd m53 'rk*2k'
Rmb53 m53 vss 'rk*2k'
Xroute53 p53 m53 en53 enb53 p m vdd vss isolate
Rpa54 vdd p54 'rk*1k*(3-2*54/64)'
Rpb54 p54 vss 'rk*1k*(1+2*54/64)'
Rma54 vdd m54 'rk*2k'
Rmb54 m54 vss 'rk*2k'
Xroute54 p54 m54 en54 enb54 p m vdd vss isolate
Rpa55 vdd p55 'rk*1k*(3-2*55/64)'
Rpb55 p55 vss 'rk*1k*(1+2*55/64)'
Rma55 vdd m55 'rk*2k'
Rmb55 m55 vss 'rk*2k'
Xroute55 p55 m55 en55 enb55 p m vdd vss isolate
Rpa56 vdd p56 'rk*1k*(3-2*56/64)'
Rpb56 p56 vss 'rk*1k*(1+2*56/64)'
Rma56 vdd m56 'rk*2k'
Rmb56 m56 vss 'rk*2k'
Xroute56 p56 m56 en56 enb56 p m vdd vss isolate
Rpa57 vdd p57 'rk*1k*(3-2*57/64)'
Rpb57 p57 vss 'rk*1k*(1+2*57/64)'
Rma57 vdd m57 'rk*2k'
Rmb57 m57 vss 'rk*2k'
Xroute57 p57 m57 en57 enb57 p m vdd vss isolate
Rpa58 vdd p58 'rk*1k*(3-2*58/64)'
Rpb58 p58 vss 'rk*1k*(1+2*58/64)'
Rma58 vdd m58 'rk*2k'
Rmb58 m58 vss 'rk*2k'
Xroute58 p58 m58 en58 enb58 p m vdd vss isolate
Rpa59 vdd p59 'rk*1k*(3-2*59/64)'
Rpb59 p59 vss 'rk*1k*(1+2*59/64)'
Rma59 vdd m59 'rk*2k'
Rmb59 m59 vss 'rk*2k'
Xroute59 p59 m59 en59 enb59 p m vdd vss isolate
Rpa60 vdd p60 'rk*1k*(3-2*60/64)'
Rpb60 p60 vss 'rk*1k*(1+2*60/64)'
Rma60 vdd m60 'rk*2k'
Rmb60 m60 vss 'rk*2k'
Xroute60 p60 m60 en60 enb60 p m vdd vss isolate
Rpa61 vdd p61 'rk*1k*(3-2*61/64)'
Rpb61 p61 vss 'rk*1k*(1+2*61/64)'
Rma61 vdd m61 'rk*2k'
Rmb61 m61 vss 'rk*2k'
Xroute61 p61 m61 en61 enb61 p m vdd vss isolate
Rpa62 vdd p62 'rk*1k*(3-2*62/64)'
Rpb62 p62 vss 'rk*1k*(1+2*62/64)'
Rma62 vdd m62 'rk*2k'
Rmb62 m62 vss 'rk*2k'
Xroute62 p62 m62 en62 enb62 p m vdd vss isolate
Rpa63 vdd p63 'rk*1k*(3-2*63/64)'
Rpb63 p63 vss 'rk*1k*(1+2*63/64)'
Rma63 vdd m63 'rk*2k'
Rmb63 m63 vss 'rk*2k'
Xroute63 p63 m63 en63 enb63 p m vdd vss isolate
Xread p m out vdd vss instrument
.ends sys_sensorhub_guard_64
