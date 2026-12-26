* Adapted from Analog Circuits SKY130. analogtobi_3066, clock. See docs/blocks.md.
.subckt blk_at_3066_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n15 vss vss ${nmos} ${width}
${prefix}3 vout1 n15 n11 n16 ${pmos} ${mir}
${prefix}4 n15 vss n11 n16 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n13 vb2 vss vss ${nmos} ${width}
${prefix}11 n10 vb2 vss vss ${nmos} ${width}
${prefix}12 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n13 vdd vdd ${pmos} ${mir}
R14 vb2 n10 10k
${prefix}15 vin1 n17 n14 vss ${nmos} ${width}
${prefix}16 n14 n18 n15 vss ${nmos} ${width}
C17 n15 vout1 1p
C18 n14 vss 1p
${prefix}19 vss n8 n17 vss ${nmos} ${width}
${prefix}20 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n8 n17 vdd ${pmos} ${mir}
${prefix}23 vss n9 n18 vss ${nmos} ${width}
${prefix}24 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n9 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n9 n18 vdd ${pmos} ${mir}
.ends blk_at_3066_clock
