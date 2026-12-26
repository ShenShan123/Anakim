* Adapted from Analog Circuits SKY130. analogtobi_3118, core. See docs/blocks.md.
.subckt blk_at_3118 vb1 vclk1 vclk2 vdd vin1 vout1 vss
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
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n8 n10 vb1 vss ${nmos} ${width}
${prefix}14 n10 vb1 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}18 n9 vclk2 n10 vss ${nmos} ${width}
C19 n10 vout1 1p
C20 n9 vss 1p
.ends blk_at_3118
