* Adapted from Analog Circuits SKY130. analogtobi_0757, core. See docs/blocks.md.
.subckt blk_at_0757 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n9 vclk1 n16 vss ${nmos} ${width}
${prefix}2 n16 vclk2 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 vss vss ${nmos} ${width}
${prefix}4 n13 n8 vss vss ${nmos} ${width}
${prefix}5 n8 n8 vss vss ${nmos} ${width}
${prefix}6 n7 vb1 vss vss ${nmos} ${width}
${prefix}7 n11 n8 vss vss ${nmos} ${width}
${prefix}8 n12 vss n11 n11 ${nmos} ${width}
${prefix}9 n10 n9 n11 n11 ${nmos} ${width}
${prefix}10 n14 n14 n8 n8 ${nmos} ${width}
${prefix}11 vdd n12 n13 vdd ${nmos} ${width}
${prefix}12 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n7 vdd vdd ${pmos} ${mir}
R17 vin1 n16 10k
R18 n16 vout1 10k
R19 n12 n15 10k
C20 n9 vout1 1p
C21 n15 vout1 1p
.ends blk_at_0757
