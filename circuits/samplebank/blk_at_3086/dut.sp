* Adapted from Analog Circuits SKY130. analogtobi_3086, core. See docs/blocks.md.
.subckt blk_at_3086 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n16 n15 n14 vss ${nmos} ${width}
${prefix}3 n14 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n12 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n10 vdd ${pmos} ${mir}
${prefix}6 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n13 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 vb3 n13 vss vss ${nmos} ${width}
${prefix}12 n9 n13 vss vss ${nmos} ${width}
${prefix}13 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n13 vb3 vdd vdd ${pmos} ${mir}
R15 n13 n9 10k
${prefix}16 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}17 n14 vclk2 n15 vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 vss 1p
.ends blk_at_3086
