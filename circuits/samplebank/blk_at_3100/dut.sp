* Adapted from Analog Circuits SKY130. analogtobi_3100, core. See docs/blocks.md.
.subckt blk_at_3100 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n14 n13 n12 vss ${nmos} ${width}
${prefix}3 n12 vb1 vss vss ${nmos} ${width}
${prefix}4 n14 n10 n9 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n8 vdd ${pmos} ${mir}
${prefix}6 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n11 vss vss ${nmos} ${width}
${prefix}9 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 n16 vdd ${pmos} ${mir}
${prefix}11 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb2 vdd vdd ${pmos} ${mir}
R13 n15 vss 10k
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 vb2 n11 n15 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}17 n12 vclk2 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
.ends blk_at_3100
