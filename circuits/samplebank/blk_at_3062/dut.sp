* Adapted from Analog Circuits SKY130. analogtobi_3062, core. See docs/blocks.md.
.subckt blk_at_3062 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n12 vss vss ${nmos} ${width}
${prefix}3 vout1 n12 n8 n13 ${pmos} ${mir}
${prefix}4 n12 vss n8 n13 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n7 vss vss ${nmos} ${width}
${prefix}9 n14 n7 vss vss ${nmos} ${width}
${prefix}10 vb1 n10 n14 vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}16 n11 vclk2 n12 vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 vss 1p
.ends blk_at_3062
