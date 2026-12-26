* Anakim gainbank park, 80 paths. See docs/modules.md.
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

.subckt predecode vin r0 nb0 r1 nb1 r2 nb2 r3 nb3 r4 nb4 r5 nb5 r6 nb6 r7 nb7 r8 nb8 r9 nb9 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss
Eword word vss vol='min(79,floor(80*v(vin,vss)/vd+0.001))*vd/80'
Erow row vss vol='floor(10*v(word,vss)/vd+0.001)*vd/10'
Ecol col vss vol='v(word,row)'
Er0 ur0 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-0))'
Xr0 ur0 r0 vdd vss hd_buf_1
Enb0 unb0 vss vol='vd*max(0,min(1,1-10*v(row,vss)/vd))'
Xnb0 unb0 nb0 vdd vss hd_buf_1
Er1 ur1 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-1))'
Xr1 ur1 r1 vdd vss hd_buf_1
Enb1 unb1 vss vol='vd*max(0,min(1,2-10*v(row,vss)/vd))'
Xnb1 unb1 nb1 vdd vss hd_buf_1
Er2 ur2 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-2))'
Xr2 ur2 r2 vdd vss hd_buf_1
Enb2 unb2 vss vol='vd*max(0,min(1,3-10*v(row,vss)/vd))'
Xnb2 unb2 nb2 vdd vss hd_buf_1
Er3 ur3 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-3))'
Xr3 ur3 r3 vdd vss hd_buf_1
Enb3 unb3 vss vol='vd*max(0,min(1,4-10*v(row,vss)/vd))'
Xnb3 unb3 nb3 vdd vss hd_buf_1
Er4 ur4 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-4))'
Xr4 ur4 r4 vdd vss hd_buf_1
Enb4 unb4 vss vol='vd*max(0,min(1,5-10*v(row,vss)/vd))'
Xnb4 unb4 nb4 vdd vss hd_buf_1
Er5 ur5 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-5))'
Xr5 ur5 r5 vdd vss hd_buf_1
Enb5 unb5 vss vol='vd*max(0,min(1,6-10*v(row,vss)/vd))'
Xnb5 unb5 nb5 vdd vss hd_buf_1
Er6 ur6 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-6))'
Xr6 ur6 r6 vdd vss hd_buf_1
Enb6 unb6 vss vol='vd*max(0,min(1,7-10*v(row,vss)/vd))'
Xnb6 unb6 nb6 vdd vss hd_buf_1
Er7 ur7 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-7))'
Xr7 ur7 r7 vdd vss hd_buf_1
Enb7 unb7 vss vol='vd*max(0,min(1,8-10*v(row,vss)/vd))'
Xnb7 unb7 nb7 vdd vss hd_buf_1
Er8 ur8 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-8))'
Xr8 ur8 r8 vdd vss hd_buf_1
Enb8 unb8 vss vol='vd*max(0,min(1,9-10*v(row,vss)/vd))'
Xnb8 unb8 nb8 vdd vss hd_buf_1
Er9 ur9 vss vol='vd*max(0,1-abs(10*v(row,vss)/vd-9))'
Xr9 ur9 r9 vdd vss hd_buf_1
Enb9 unb9 vss vol='vd*max(0,min(1,10-10*v(row,vss)/vd))'
Xnb9 unb9 nb9 vdd vss hd_buf_1
Ec0 uc0 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-0))'
Xc0 uc0 c0 vdd vss hd_buf_1
Ec1 uc1 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-1))'
Xc1 uc1 c1 vdd vss hd_buf_1
Ec2 uc2 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-2))'
Xc2 uc2 c2 vdd vss hd_buf_1
Ec3 uc3 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-3))'
Xc3 uc3 c3 vdd vss hd_buf_1
Ec4 uc4 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-4))'
Xc4 uc4 c4 vdd vss hd_buf_1
Ec5 uc5 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-5))'
Xc5 uc5 c5 vdd vss hd_buf_1
Ec6 uc6 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-6))'
Xc6 uc6 c6 vdd vss hd_buf_1
Ec7 uc7 vss vol='vd*max(0,min(1,80*v(col,vss)/vd-7))'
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
Rin tap sense 'rk*80*10k'
.ends gainleg

.subckt amplifier sense out vdd vss
Xfront sense first vdd vss hd_inv_1
Rf first sense 'rk*10k'
Ri first second 'rk*10k'
Xrestore second out vdd vss hd_inv_1
Rback out second 'rk*10k'
.ends amplifier

.subckt sys_gainbank_park_80 vin a out vdd vss
Xdecode vin r0 nb0 r1 nb1 r2 nb2 r3 nb3 r4 nb4 r5 nb5 r6 nb6 r7 nb7 r8 nb8 r9 nb9 c0 c1 c2 c3 c4 c5 c6 c7 vdd vss predecode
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
Xsel24 r3 c0 nb3 en24 enb24 vdd vss selectunit
Xsel25 r3 c1 nb3 en25 enb25 vdd vss selectunit
Xsel26 r3 c2 nb3 en26 enb26 vdd vss selectunit
Xsel27 r3 c3 nb3 en27 enb27 vdd vss selectunit
Xsel28 r3 c4 nb3 en28 enb28 vdd vss selectunit
Xsel29 r3 c5 nb3 en29 enb29 vdd vss selectunit
Xsel30 r3 c6 nb3 en30 enb30 vdd vss selectunit
Xsel31 r3 c7 nb3 en31 enb31 vdd vss selectunit
Xsel32 r4 c0 nb4 en32 enb32 vdd vss selectunit
Xsel33 r4 c1 nb4 en33 enb33 vdd vss selectunit
Xsel34 r4 c2 nb4 en34 enb34 vdd vss selectunit
Xsel35 r4 c3 nb4 en35 enb35 vdd vss selectunit
Xsel36 r4 c4 nb4 en36 enb36 vdd vss selectunit
Xsel37 r4 c5 nb4 en37 enb37 vdd vss selectunit
Xsel38 r4 c6 nb4 en38 enb38 vdd vss selectunit
Xsel39 r4 c7 nb4 en39 enb39 vdd vss selectunit
Xsel40 r5 c0 nb5 en40 enb40 vdd vss selectunit
Xsel41 r5 c1 nb5 en41 enb41 vdd vss selectunit
Xsel42 r5 c2 nb5 en42 enb42 vdd vss selectunit
Xsel43 r5 c3 nb5 en43 enb43 vdd vss selectunit
Xsel44 r5 c4 nb5 en44 enb44 vdd vss selectunit
Xsel45 r5 c5 nb5 en45 enb45 vdd vss selectunit
Xsel46 r5 c6 nb5 en46 enb46 vdd vss selectunit
Xsel47 r5 c7 nb5 en47 enb47 vdd vss selectunit
Xsel48 r6 c0 nb6 en48 enb48 vdd vss selectunit
Xsel49 r6 c1 nb6 en49 enb49 vdd vss selectunit
Xsel50 r6 c2 nb6 en50 enb50 vdd vss selectunit
Xsel51 r6 c3 nb6 en51 enb51 vdd vss selectunit
Xsel52 r6 c4 nb6 en52 enb52 vdd vss selectunit
Xsel53 r6 c5 nb6 en53 enb53 vdd vss selectunit
Xsel54 r6 c6 nb6 en54 enb54 vdd vss selectunit
Xsel55 r6 c7 nb6 en55 enb55 vdd vss selectunit
Xsel56 r7 c0 nb7 en56 enb56 vdd vss selectunit
Xsel57 r7 c1 nb7 en57 enb57 vdd vss selectunit
Xsel58 r7 c2 nb7 en58 enb58 vdd vss selectunit
Xsel59 r7 c3 nb7 en59 enb59 vdd vss selectunit
Xsel60 r7 c4 nb7 en60 enb60 vdd vss selectunit
Xsel61 r7 c5 nb7 en61 enb61 vdd vss selectunit
Xsel62 r7 c6 nb7 en62 enb62 vdd vss selectunit
Xsel63 r7 c7 nb7 en63 enb63 vdd vss selectunit
Xsel64 r8 c0 nb8 en64 enb64 vdd vss selectunit
Xsel65 r8 c1 nb8 en65 enb65 vdd vss selectunit
Xsel66 r8 c2 nb8 en66 enb66 vdd vss selectunit
Xsel67 r8 c3 nb8 en67 enb67 vdd vss selectunit
Xsel68 r8 c4 nb8 en68 enb68 vdd vss selectunit
Xsel69 r8 c5 nb8 en69 enb69 vdd vss selectunit
Xsel70 r8 c6 nb8 en70 enb70 vdd vss selectunit
Xsel71 r8 c7 nb8 en71 enb71 vdd vss selectunit
Xsel72 r9 c0 nb9 en72 enb72 vdd vss selectunit
Xsel73 r9 c1 nb9 en73 enb73 vdd vss selectunit
Xsel74 r9 c2 nb9 en74 enb74 vdd vss selectunit
Xsel75 r9 c3 nb9 en75 enb75 vdd vss selectunit
Xsel76 r9 c4 nb9 en76 enb76 vdd vss selectunit
Xsel77 r9 c5 nb9 en77 enb77 vdd vss selectunit
Xsel78 r9 c6 nb9 en78 enb78 vdd vss selectunit
Xsel79 r9 c7 nb9 en79 enb79 vdd vss selectunit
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
Xleg8 a mid en8 enb8 sense vdd vss gainleg
Xleg9 a mid en9 enb9 sense vdd vss gainleg
Xleg10 a mid en10 enb10 sense vdd vss gainleg
Xleg11 a mid en11 enb11 sense vdd vss gainleg
Xleg12 a mid en12 enb12 sense vdd vss gainleg
Xleg13 a mid en13 enb13 sense vdd vss gainleg
Xleg14 a mid en14 enb14 sense vdd vss gainleg
Xleg15 a mid en15 enb15 sense vdd vss gainleg
Xleg16 a mid en16 enb16 sense vdd vss gainleg
Xleg17 a mid en17 enb17 sense vdd vss gainleg
Xleg18 a mid en18 enb18 sense vdd vss gainleg
Xleg19 a mid en19 enb19 sense vdd vss gainleg
Xleg20 a mid en20 enb20 sense vdd vss gainleg
Xleg21 a mid en21 enb21 sense vdd vss gainleg
Xleg22 a mid en22 enb22 sense vdd vss gainleg
Xleg23 a mid en23 enb23 sense vdd vss gainleg
Xleg24 a mid en24 enb24 sense vdd vss gainleg
Xleg25 a mid en25 enb25 sense vdd vss gainleg
Xleg26 a mid en26 enb26 sense vdd vss gainleg
Xleg27 a mid en27 enb27 sense vdd vss gainleg
Xleg28 a mid en28 enb28 sense vdd vss gainleg
Xleg29 a mid en29 enb29 sense vdd vss gainleg
Xleg30 a mid en30 enb30 sense vdd vss gainleg
Xleg31 a mid en31 enb31 sense vdd vss gainleg
Xleg32 a mid en32 enb32 sense vdd vss gainleg
Xleg33 a mid en33 enb33 sense vdd vss gainleg
Xleg34 a mid en34 enb34 sense vdd vss gainleg
Xleg35 a mid en35 enb35 sense vdd vss gainleg
Xleg36 a mid en36 enb36 sense vdd vss gainleg
Xleg37 a mid en37 enb37 sense vdd vss gainleg
Xleg38 a mid en38 enb38 sense vdd vss gainleg
Xleg39 a mid en39 enb39 sense vdd vss gainleg
Xleg40 a mid en40 enb40 sense vdd vss gainleg
Xleg41 a mid en41 enb41 sense vdd vss gainleg
Xleg42 a mid en42 enb42 sense vdd vss gainleg
Xleg43 a mid en43 enb43 sense vdd vss gainleg
Xleg44 a mid en44 enb44 sense vdd vss gainleg
Xleg45 a mid en45 enb45 sense vdd vss gainleg
Xleg46 a mid en46 enb46 sense vdd vss gainleg
Xleg47 a mid en47 enb47 sense vdd vss gainleg
Xleg48 a mid en48 enb48 sense vdd vss gainleg
Xleg49 a mid en49 enb49 sense vdd vss gainleg
Xleg50 a mid en50 enb50 sense vdd vss gainleg
Xleg51 a mid en51 enb51 sense vdd vss gainleg
Xleg52 a mid en52 enb52 sense vdd vss gainleg
Xleg53 a mid en53 enb53 sense vdd vss gainleg
Xleg54 a mid en54 enb54 sense vdd vss gainleg
Xleg55 a mid en55 enb55 sense vdd vss gainleg
Xleg56 a mid en56 enb56 sense vdd vss gainleg
Xleg57 a mid en57 enb57 sense vdd vss gainleg
Xleg58 a mid en58 enb58 sense vdd vss gainleg
Xleg59 a mid en59 enb59 sense vdd vss gainleg
Xleg60 a mid en60 enb60 sense vdd vss gainleg
Xleg61 a mid en61 enb61 sense vdd vss gainleg
Xleg62 a mid en62 enb62 sense vdd vss gainleg
Xleg63 a mid en63 enb63 sense vdd vss gainleg
Xleg64 a mid en64 enb64 sense vdd vss gainleg
Xleg65 a mid en65 enb65 sense vdd vss gainleg
Xleg66 a mid en66 enb66 sense vdd vss gainleg
Xleg67 a mid en67 enb67 sense vdd vss gainleg
Xleg68 a mid en68 enb68 sense vdd vss gainleg
Xleg69 a mid en69 enb69 sense vdd vss gainleg
Xleg70 a mid en70 enb70 sense vdd vss gainleg
Xleg71 a mid en71 enb71 sense vdd vss gainleg
Xleg72 a mid en72 enb72 sense vdd vss gainleg
Xleg73 a mid en73 enb73 sense vdd vss gainleg
Xleg74 a mid en74 enb74 sense vdd vss gainleg
Xleg75 a mid en75 enb75 sense vdd vss gainleg
Xleg76 a mid en76 enb76 sense vdd vss gainleg
Xleg77 a mid en77 enb77 sense vdd vss gainleg
Xleg78 a mid en78 enb78 sense vdd vss gainleg
Xleg79 a mid en79 enb79 sense vdd vss gainleg
Xread sense out vdd vss amplifier
.ends sys_gainbank_park_80
