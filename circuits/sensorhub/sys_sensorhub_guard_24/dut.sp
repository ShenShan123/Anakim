* Anakim sensorhub guard, 24 paths. See docs/modules.md.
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

.subckt predecode vin r0 r1 r2 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(23,floor(24*v(vin,vss)/vd+0.001))*vd/24'
Erow row vss vol='floor(3*v(word,vss)/vd+0.001)*vd/3'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,1-abs(24*v(col,vss)/vd-7))'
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

.subckt sys_sensorhub_guard_24 vin out vdd vss
Xdecode vin r0 r1 r2 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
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
Rpa0 vdd p0 'rk*1k*(3-2*0/24)'
Rpb0 p0 vss 'rk*1k*(1+2*0/24)'
Rma0 vdd m0 'rk*2k'
Rmb0 m0 vss 'rk*2k'
Xroute0 p0 m0 en0 enb0 p m vdd vss isolate
Rpa1 vdd p1 'rk*1k*(3-2*1/24)'
Rpb1 p1 vss 'rk*1k*(1+2*1/24)'
Rma1 vdd m1 'rk*2k'
Rmb1 m1 vss 'rk*2k'
Xroute1 p1 m1 en1 enb1 p m vdd vss isolate
Rpa2 vdd p2 'rk*1k*(3-2*2/24)'
Rpb2 p2 vss 'rk*1k*(1+2*2/24)'
Rma2 vdd m2 'rk*2k'
Rmb2 m2 vss 'rk*2k'
Xroute2 p2 m2 en2 enb2 p m vdd vss isolate
Rpa3 vdd p3 'rk*1k*(3-2*3/24)'
Rpb3 p3 vss 'rk*1k*(1+2*3/24)'
Rma3 vdd m3 'rk*2k'
Rmb3 m3 vss 'rk*2k'
Xroute3 p3 m3 en3 enb3 p m vdd vss isolate
Rpa4 vdd p4 'rk*1k*(3-2*4/24)'
Rpb4 p4 vss 'rk*1k*(1+2*4/24)'
Rma4 vdd m4 'rk*2k'
Rmb4 m4 vss 'rk*2k'
Xroute4 p4 m4 en4 enb4 p m vdd vss isolate
Rpa5 vdd p5 'rk*1k*(3-2*5/24)'
Rpb5 p5 vss 'rk*1k*(1+2*5/24)'
Rma5 vdd m5 'rk*2k'
Rmb5 m5 vss 'rk*2k'
Xroute5 p5 m5 en5 enb5 p m vdd vss isolate
Rpa6 vdd p6 'rk*1k*(3-2*6/24)'
Rpb6 p6 vss 'rk*1k*(1+2*6/24)'
Rma6 vdd m6 'rk*2k'
Rmb6 m6 vss 'rk*2k'
Xroute6 p6 m6 en6 enb6 p m vdd vss isolate
Rpa7 vdd p7 'rk*1k*(3-2*7/24)'
Rpb7 p7 vss 'rk*1k*(1+2*7/24)'
Rma7 vdd m7 'rk*2k'
Rmb7 m7 vss 'rk*2k'
Xroute7 p7 m7 en7 enb7 p m vdd vss isolate
Rpa8 vdd p8 'rk*1k*(3-2*8/24)'
Rpb8 p8 vss 'rk*1k*(1+2*8/24)'
Rma8 vdd m8 'rk*2k'
Rmb8 m8 vss 'rk*2k'
Xroute8 p8 m8 en8 enb8 p m vdd vss isolate
Rpa9 vdd p9 'rk*1k*(3-2*9/24)'
Rpb9 p9 vss 'rk*1k*(1+2*9/24)'
Rma9 vdd m9 'rk*2k'
Rmb9 m9 vss 'rk*2k'
Xroute9 p9 m9 en9 enb9 p m vdd vss isolate
Rpa10 vdd p10 'rk*1k*(3-2*10/24)'
Rpb10 p10 vss 'rk*1k*(1+2*10/24)'
Rma10 vdd m10 'rk*2k'
Rmb10 m10 vss 'rk*2k'
Xroute10 p10 m10 en10 enb10 p m vdd vss isolate
Rpa11 vdd p11 'rk*1k*(3-2*11/24)'
Rpb11 p11 vss 'rk*1k*(1+2*11/24)'
Rma11 vdd m11 'rk*2k'
Rmb11 m11 vss 'rk*2k'
Xroute11 p11 m11 en11 enb11 p m vdd vss isolate
Rpa12 vdd p12 'rk*1k*(3-2*12/24)'
Rpb12 p12 vss 'rk*1k*(1+2*12/24)'
Rma12 vdd m12 'rk*2k'
Rmb12 m12 vss 'rk*2k'
Xroute12 p12 m12 en12 enb12 p m vdd vss isolate
Rpa13 vdd p13 'rk*1k*(3-2*13/24)'
Rpb13 p13 vss 'rk*1k*(1+2*13/24)'
Rma13 vdd m13 'rk*2k'
Rmb13 m13 vss 'rk*2k'
Xroute13 p13 m13 en13 enb13 p m vdd vss isolate
Rpa14 vdd p14 'rk*1k*(3-2*14/24)'
Rpb14 p14 vss 'rk*1k*(1+2*14/24)'
Rma14 vdd m14 'rk*2k'
Rmb14 m14 vss 'rk*2k'
Xroute14 p14 m14 en14 enb14 p m vdd vss isolate
Rpa15 vdd p15 'rk*1k*(3-2*15/24)'
Rpb15 p15 vss 'rk*1k*(1+2*15/24)'
Rma15 vdd m15 'rk*2k'
Rmb15 m15 vss 'rk*2k'
Xroute15 p15 m15 en15 enb15 p m vdd vss isolate
Rpa16 vdd p16 'rk*1k*(3-2*16/24)'
Rpb16 p16 vss 'rk*1k*(1+2*16/24)'
Rma16 vdd m16 'rk*2k'
Rmb16 m16 vss 'rk*2k'
Xroute16 p16 m16 en16 enb16 p m vdd vss isolate
Rpa17 vdd p17 'rk*1k*(3-2*17/24)'
Rpb17 p17 vss 'rk*1k*(1+2*17/24)'
Rma17 vdd m17 'rk*2k'
Rmb17 m17 vss 'rk*2k'
Xroute17 p17 m17 en17 enb17 p m vdd vss isolate
Rpa18 vdd p18 'rk*1k*(3-2*18/24)'
Rpb18 p18 vss 'rk*1k*(1+2*18/24)'
Rma18 vdd m18 'rk*2k'
Rmb18 m18 vss 'rk*2k'
Xroute18 p18 m18 en18 enb18 p m vdd vss isolate
Rpa19 vdd p19 'rk*1k*(3-2*19/24)'
Rpb19 p19 vss 'rk*1k*(1+2*19/24)'
Rma19 vdd m19 'rk*2k'
Rmb19 m19 vss 'rk*2k'
Xroute19 p19 m19 en19 enb19 p m vdd vss isolate
Rpa20 vdd p20 'rk*1k*(3-2*20/24)'
Rpb20 p20 vss 'rk*1k*(1+2*20/24)'
Rma20 vdd m20 'rk*2k'
Rmb20 m20 vss 'rk*2k'
Xroute20 p20 m20 en20 enb20 p m vdd vss isolate
Rpa21 vdd p21 'rk*1k*(3-2*21/24)'
Rpb21 p21 vss 'rk*1k*(1+2*21/24)'
Rma21 vdd m21 'rk*2k'
Rmb21 m21 vss 'rk*2k'
Xroute21 p21 m21 en21 enb21 p m vdd vss isolate
Rpa22 vdd p22 'rk*1k*(3-2*22/24)'
Rpb22 p22 vss 'rk*1k*(1+2*22/24)'
Rma22 vdd m22 'rk*2k'
Rmb22 m22 vss 'rk*2k'
Xroute22 p22 m22 en22 enb22 p m vdd vss isolate
Rpa23 vdd p23 'rk*1k*(3-2*23/24)'
Rpb23 p23 vss 'rk*1k*(1+2*23/24)'
Rma23 vdd m23 'rk*2k'
Rmb23 m23 vss 'rk*2k'
Xroute23 p23 m23 en23 enb23 p m vdd vss isolate
Xread p m out vdd vss instrument
.ends sys_sensorhub_guard_24
