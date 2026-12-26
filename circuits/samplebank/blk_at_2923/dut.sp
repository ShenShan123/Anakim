* Adapted from Analog Circuits SKY130. analogtobi_2923, core. See docs/blocks.md.
.subckt blk_at_2923 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n15 ${pmos} ${mir}
${prefix}2 n13 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 n18 vss vss ${nmos} ${width}
${prefix}10 n18 n18 vss vss ${nmos} ${width}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n10 vb2 vss vss ${nmos} ${width}
${prefix}15 n8 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vb2 n10 vdd vdd ${pmos} ${mir}
R18 vb2 n8 10k
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends blk_at_2923
