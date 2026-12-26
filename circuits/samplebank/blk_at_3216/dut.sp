* Adapted from Analog Circuits SKY130. analogtobi_3216, core. See docs/blocks.md.
.subckt blk_at_3216 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n12 vss n11 vss ${nmos} ${width}
${prefix}4 n9 n15 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n8 n10 vb1 vss ${nmos} ${width}
${prefix}14 n10 vb1 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}18 n14 vclk2 n15 vss ${nmos} ${width}
${prefix}19 n14 vclk1 vss vss ${nmos} ${width}
${prefix}20 n13 vclk2 vss vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 n13 1p
.ends blk_at_3216
