* Adapted from Analog Circuits SKY130. analogtobi_0642, core. See docs/blocks.md.
.subckt blk_at_0642 vcont1 vdd vout1 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 n6 n8 vss vss ${nmos} ${width}
${prefix}3 n8 n10 vss vss ${nmos} ${width}
${prefix}4 n10 n8 vss vss ${nmos} ${width}
${prefix}5 n8 n5 vss vss ${nmos} ${width}
${prefix}6 n14 n14 vss vss ${nmos} ${width}
${prefix}7 n5 n14 vss vss ${nmos} ${width}
${prefix}8 n13 n12 n15 vss ${nmos} ${width}
${prefix}9 n16 n7 n15 vss ${nmos} ${width}
${prefix}10 n12 vcont1 vdd vdd ${pmos} ${mir}
${prefix}11 n13 n16 n12 n12 ${pmos} ${mir}
${prefix}12 n16 n16 n12 n12 ${pmos} ${mir}
${prefix}13 n13 n13 n12 n12 ${pmos} ${mir}
${prefix}14 n11 n13 n12 n12 ${pmos} ${mir}
${prefix}15 n10 n8 n11 n12 ${pmos} ${mir}
${prefix}16 n8 n10 n12 n12 ${pmos} ${mir}
${prefix}17 n5 n7 n9 n9 ${pmos} ${mir}
${prefix}18 n14 vss n9 n9 ${pmos} ${mir}
R19 n15 n9 10k
R20 n7 n6 10k
R21 vdd n7 10k
C22 n7 vss 1p
D23 vdd vout1 external_d
.model external_d D is=1e-14 n=1 rs=1
.ends blk_at_0642
