* Adapted from Analog Circuits SKY130. analogtobi_3110, core. See docs/blocks.md.
.subckt blk_at_3110 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n10 n8 vss ${nmos} ${width}
${prefix}2 vout1 n10 n9 vss ${nmos} ${width}
${prefix}3 n9 n14 vss vss ${nmos} ${width}
${prefix}4 n8 n14 vss vss ${nmos} ${width}
${prefix}5 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n13 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
${prefix}8 n17 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n10 n17 vss ${nmos} ${width}
${prefix}10 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n11 vdd vdd ${pmos} ${mir}
R13 n15 vss 10k
${prefix}14 vb2 vb2 vss vss ${nmos} ${width}
${prefix}15 n11 vb2 n15 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}17 n12 vclk2 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
.ends blk_at_3110
