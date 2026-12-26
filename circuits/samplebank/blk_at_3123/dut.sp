* Adapted from Analog Circuits SKY130. analogtobi_3123, core. See docs/blocks.md.
.subckt blk_at_3123 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n14 vss vss ${nmos} ${width}
${prefix}6 n12 vss n11 vss ${nmos} ${width}
${prefix}7 n10 n10 n11 vss ${nmos} ${width}
${prefix}8 n11 n7 vss vss ${nmos} ${width}
${prefix}9 vout1 n14 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
R14 vdd n8 10k
${prefix}15 n14 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}20 n9 vclk2 n10 vss ${nmos} ${width}
C21 n10 vout1 1p
C22 n9 vss 1p
.ends blk_at_3123
