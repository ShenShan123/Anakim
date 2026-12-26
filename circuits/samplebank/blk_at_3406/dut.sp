* Adapted from Analog Circuits SKY130. analogtobi_3406, core. See docs/blocks.md.
.subckt blk_at_3406 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vss n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
R12 vdd n8 10k
${prefix}13 n18 n8 vss vss ${nmos} ${width}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n18 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}18 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}19 n16 vclk1 vss vss ${nmos} ${width}
${prefix}20 n15 vclk2 vss vss ${nmos} ${width}
C21 n17 vout1 1p
C22 n16 n15 1p
.ends blk_at_3406
