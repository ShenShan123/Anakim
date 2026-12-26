* Adapted from Analog Circuits SKY130. analogtobi_3106, core. See docs/blocks.md.
.subckt blk_at_3106 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n11 n9 vss ${nmos} ${width}
${prefix}2 vout1 n11 n10 vss ${nmos} ${width}
${prefix}3 n10 n15 vss vss ${nmos} ${width}
${prefix}4 n9 n15 vss vss ${nmos} ${width}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 n14 n16 ${pmos} ${mir}
${prefix}7 n15 vss n14 n16 ${pmos} ${mir}
${prefix}8 n17 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 n17 vss ${nmos} ${width}
${prefix}10 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n12 vb2 vss vss ${nmos} ${width}
${prefix}12 n8 vb2 vss vss ${nmos} ${width}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n12 vdd vdd ${pmos} ${mir}
R15 vb2 n8 10k
${prefix}16 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}17 n13 vclk2 n14 vss ${nmos} ${width}
C18 n14 vout1 1p
C19 n13 vss 1p
.ends blk_at_3106
