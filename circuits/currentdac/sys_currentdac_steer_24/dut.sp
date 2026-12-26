* Anakim currentdac steer, 24 paths. See docs/modules.md.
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

.subckt predecode vin r0 nb0 r1 nb1 r2 nb2 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(23,floor(24*v(vin,vss)/vd+0.001))*vd/24'
Erow row vss vol='floor(3*v(word,vss)/vd+0.001)*vd/3'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Enb0 unb0 vss vol='vd*max(0,min(1,1-3*v(row,vss)/vd))'
Xnb0 unb0 nb0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Enb1 unb1 vss vol='vd*max(0,min(1,2-3*v(row,vss)/vd))'
Xnb1 unb1 nb1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(3*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Enb2 unb2 vss vol='vd*max(0,min(1,3-3*v(row,vss)/vd))'
Xnb2 unb2 nb2 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,min(1,24*v(col,vss)/vd-7))'
Xc7 uc7 c7 vdd vss hd_buf_1
.ends predecode

.subckt selectunit row col nfull en enb vdd vss
Xpart row col half vdd vss hd_nand2_1
Xjoin half nfull en vdd vss hd_nand2_1
Xbar en enb vdd vss hd_inv_1
.ends selectunit

.subckt reference bias vdd vss
${prefix}ref bias bias vdd vdd ${pmos} ${mir}
Rset bias vss 'rk*24*500'
.ends reference

.subckt currentunit bias en enb out dummy vdd vss
${prefix}unit src bias vdd vdd ${pmos} ${mir}
${prefix}out out enb src vdd ${pmos} ${mir}
${prefix}dump dummy en src vdd ${pmos} ${mir}
.ends currentunit

.subckt sys_currentdac_steer_24 vin out vdd vss
Xdecode vin r0 nb0 r1 nb1 r2 nb2 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
Xsel0 r0 c0 nb0 en0 enb0 vdd vss selectunit
Xsel1 r0 c1 nb0 en1 enb1 vdd vss selectunit
Xsel2 r0 c2 nb0 en2 enb2 vdd vss selectunit
Xsel3 r0 c3 nb0 en3 enb3 vdd vss selectunit
Xsel4 r0 c4 nb0 en4 enb4 vdd vss selectunit
Xsel5 r0 c5 nb0 en5 enb5 vdd vss selectunit
Xsel6 r0 c6 nb0 en6 enb6 vdd vss selectunit
Xsel7 r0 c7 nb0 en7 enb7 vdd vss selectunit
Xsel8 r1 c0 nb1 en8 enb8 vdd vss selectunit
Xsel9 r1 c1 nb1 en9 enb9 vdd vss selectunit
Xsel10 r1 c2 nb1 en10 enb10 vdd vss selectunit
Xsel11 r1 c3 nb1 en11 enb11 vdd vss selectunit
Xsel12 r1 c4 nb1 en12 enb12 vdd vss selectunit
Xsel13 r1 c5 nb1 en13 enb13 vdd vss selectunit
Xsel14 r1 c6 nb1 en14 enb14 vdd vss selectunit
Xsel15 r1 c7 nb1 en15 enb15 vdd vss selectunit
Xsel16 r2 c0 nb2 en16 enb16 vdd vss selectunit
Xsel17 r2 c1 nb2 en17 enb17 vdd vss selectunit
Xsel18 r2 c2 nb2 en18 enb18 vdd vss selectunit
Xsel19 r2 c3 nb2 en19 enb19 vdd vss selectunit
Xsel20 r2 c4 nb2 en20 enb20 vdd vss selectunit
Xsel21 r2 c5 nb2 en21 enb21 vdd vss selectunit
Xsel22 r2 c6 nb2 en22 enb22 vdd vss selectunit
Xsel23 r2 c7 nb2 en23 enb23 vdd vss selectunit
Xref bias vdd vss reference
Rdummy dummy vss 5k
Xunit0 bias en0 enb0 out dummy vdd vss currentunit
Xunit1 bias en1 enb1 out dummy vdd vss currentunit
Xunit2 bias en2 enb2 out dummy vdd vss currentunit
Xunit3 bias en3 enb3 out dummy vdd vss currentunit
Xunit4 bias en4 enb4 out dummy vdd vss currentunit
Xunit5 bias en5 enb5 out dummy vdd vss currentunit
Xunit6 bias en6 enb6 out dummy vdd vss currentunit
Xunit7 bias en7 enb7 out dummy vdd vss currentunit
Xunit8 bias en8 enb8 out dummy vdd vss currentunit
Xunit9 bias en9 enb9 out dummy vdd vss currentunit
Xunit10 bias en10 enb10 out dummy vdd vss currentunit
Xunit11 bias en11 enb11 out dummy vdd vss currentunit
Xunit12 bias en12 enb12 out dummy vdd vss currentunit
Xunit13 bias en13 enb13 out dummy vdd vss currentunit
Xunit14 bias en14 enb14 out dummy vdd vss currentunit
Xunit15 bias en15 enb15 out dummy vdd vss currentunit
Xunit16 bias en16 enb16 out dummy vdd vss currentunit
Xunit17 bias en17 enb17 out dummy vdd vss currentunit
Xunit18 bias en18 enb18 out dummy vdd vss currentunit
Xunit19 bias en19 enb19 out dummy vdd vss currentunit
Xunit20 bias en20 enb20 out dummy vdd vss currentunit
Xunit21 bias en21 enb21 out dummy vdd vss currentunit
Xunit22 bias en22 enb22 out dummy vdd vss currentunit
Xunit23 bias en23 enb23 out dummy vdd vss currentunit
.ends sys_currentdac_steer_24
