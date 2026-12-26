* Adapted from Analog Circuits SKY130. analogtobi_3285, core. See docs/blocks.md.
.subckt blk_at_3285 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n15 n10 n14 ${pmos} ${mir}
${prefix}4 n11 vss n10 n14 ${pmos} ${mir}
${prefix}5 n10 n7 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n7 n8 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
R12 n8 vss 10k
${prefix}13 vb1 n9 n8 vss ${nmos} ${width}
${prefix}14 n9 n8 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}18 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}19 n14 vclk1 vss vss ${nmos} ${width}
${prefix}20 n13 vclk2 vss vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 n13 1p
.ends blk_at_3285
