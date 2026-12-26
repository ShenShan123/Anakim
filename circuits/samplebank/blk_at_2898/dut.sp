* Adapted from Analog Circuits SKY130. analogtobi_2898, core. See docs/blocks.md.
.subckt blk_at_2898 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 n10 n15 ${pmos} ${mir}
${prefix}2 n12 vss n10 n15 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n12 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n12 vss vss ${nmos} ${width}
${prefix}7 n16 n12 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n18 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n18 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n9 vb2 vdd vdd ${pmos} ${mir}
R16 n13 vss 10k
${prefix}17 n9 n9 vss vss ${nmos} ${width}
${prefix}18 vb2 n9 n13 vss ${nmos} ${width}
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends blk_at_2898
