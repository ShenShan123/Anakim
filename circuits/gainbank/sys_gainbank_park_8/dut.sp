* Anakim gainbank park, 8 paths. See docs/modules.md.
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

.subckt predecode vin r0 nb0 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(7,floor(8*v(vin,vss)/vd+0.001))*vd/8'
Erow row vss vol='floor(1*v(word,vss)/vd+0.001)*vd/1'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(1*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Enb0 unb0 vss vol='vd*max(0,min(1,1-1*v(row,vss)/vd))'
Xnb0 unb0 nb0 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,min(1,8*v(col,vss)/vd-7))'
Xc7 uc7 c7 vdd vss hd_buf_1
.ends predecode

.subckt selectunit row col nfull en enb vdd vss
Xpart row col half vdd vss hd_nand2_1
Xjoin half nfull en vdd vss hd_nand2_1
Xbar en enb vdd vss hd_inv_1
.ends selectunit

.subckt gainleg a mid en enb sense vdd vss
${prefix}sign tap en a vss ${nmos} ${width}
${prefix}sigp tap enb a vdd ${pmos} ${mir}
${prefix}parkn tap enb mid vss ${nmos} ${width}
${prefix}parkp tap en mid vdd ${pmos} ${mir}
Rin tap sense 'rk*8*10k'
.ends gainleg

.subckt amplifier sense out vdd vss
Xfront sense first vdd vss hd_inv_1
Rf first sense 'rk*10k'
Ri first second 'rk*10k'
Xrestore second out vdd vss hd_inv_1
Rback out second 'rk*10k'
.ends amplifier

.subckt sys_gainbank_park_8 vin a out vdd vss
Xdecode vin r0 nb0 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
Xsel0 r0 c0 nb0 en0 enb0 vdd vss selectunit
Xsel1 r0 c1 nb0 en1 enb1 vdd vss selectunit
Xsel2 r0 c2 nb0 en2 enb2 vdd vss selectunit
Xsel3 r0 c3 nb0 en3 enb3 vdd vss selectunit
Xsel4 r0 c4 nb0 en4 enb4 vdd vss selectunit
Xsel5 r0 c5 nb0 en5 enb5 vdd vss selectunit
Xsel6 r0 c6 nb0 en6 enb6 vdd vss selectunit
Xsel7 r0 c7 nb0 en7 enb7 vdd vss selectunit
Rhi vdd mid 'rk*100'
Rlo mid vss 'rk*100'
Xleg0 a mid en0 enb0 sense vdd vss gainleg
Xleg1 a mid en1 enb1 sense vdd vss gainleg
Xleg2 a mid en2 enb2 sense vdd vss gainleg
Xleg3 a mid en3 enb3 sense vdd vss gainleg
Xleg4 a mid en4 enb4 sense vdd vss gainleg
Xleg5 a mid en5 enb5 sense vdd vss gainleg
Xleg6 a mid en6 enb6 sense vdd vss gainleg
Xleg7 a mid en7 enb7 sense vdd vss gainleg
Xread sense out vdd vss amplifier
.ends sys_gainbank_park_8
