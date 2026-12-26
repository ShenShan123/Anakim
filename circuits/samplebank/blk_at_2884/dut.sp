* Adapted from Analog Circuits SKY130. analogtobi_2884, core. See docs/blocks.md.
.subckt blk_at_2884 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n15 ${pmos} ${mir}
${prefix}2 n13 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n10 vss vss ${nmos} ${width}
${prefix}13 n8 n10 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n10 vb2 vdd vdd ${pmos} ${mir}
R16 n10 n8 10k
${prefix}17 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}18 n11 vclk2 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
.ends blk_at_2884
