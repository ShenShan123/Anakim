* Anakim rdac matrix, 24 paths. See docs/modules.md.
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

.subckt contact ref en enb bus vdd vss
${prefix}tapn bus en ref vss ${nmos} ${width}
${prefix}tapp bus enb ref vdd ${pmos} ${mir}
.ends contact

.subckt bank_rdac_matrix_24 vin out vdd vss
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
Rtap23 ref23 vdd 'rk*1k'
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
Rroute0 bank0 out 'rk*100'
Rroute1 bank1 out 'rk*100'
Rroute2 bank2 out 'rk*100'
.ends bank_rdac_matrix_24
