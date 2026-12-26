* Adapted from Analog Circuits SKY130. analogtobi_3066, core. See docs/blocks.md.
.subckt blk_at_3066 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb2 vss vss ${nmos} ${width}
${prefix}11 n8 vb2 vss vss ${nmos} ${width}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n11 vdd vdd ${pmos} ${mir}
R14 vb2 n8 10k
${prefix}15 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}16 n12 vclk2 n13 vss ${nmos} ${width}
C17 n13 vout1 1p
C18 n12 vss 1p
.ends blk_at_3066
