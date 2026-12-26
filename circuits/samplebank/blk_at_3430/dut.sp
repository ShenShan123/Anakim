* Adapted from Analog Circuits SKY130. analogtobi_3430, core. See docs/blocks.md.
.subckt blk_at_3430 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vss n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n7 n8 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 vclk1 n15 vss ${nmos} ${width}
${prefix}15 n16 vclk2 n17 vss ${nmos} ${width}
${prefix}16 n16 vclk1 vss vss ${nmos} ${width}
${prefix}17 n15 vclk2 vss vss ${nmos} ${width}
C18 n17 vout1 1p
C19 n16 n15 1p
.ends blk_at_3430
