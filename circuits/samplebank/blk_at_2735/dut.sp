* Adapted from Analog Circuits SKY130. analogtobi_2735, core. See docs/blocks.md.
.subckt blk_at_2735 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 n13 n16 ${pmos} ${mir}
${prefix}4 n14 vss n13 n16 ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n15 n14 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n10 vss vss ${nmos} ${width}
${prefix}15 n8 n10 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n10 vb2 vdd vdd ${pmos} ${mir}
R18 n10 n8 10k
${prefix}19 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}20 n11 vclk2 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
.ends blk_at_2735
