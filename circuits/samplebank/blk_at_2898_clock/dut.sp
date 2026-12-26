* Adapted from Analog Circuits SKY130. analogtobi_2898, clock. See docs/blocks.md.
.subckt blk_at_2898_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 n12 n17 ${pmos} ${mir}
${prefix}2 n14 vss n12 n17 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n14 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n14 vss vss ${nmos} ${width}
${prefix}7 n18 n14 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n20 n11 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n20 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb2 vdd vdd ${pmos} ${mir}
R16 n15 vss 10k
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 vb2 n11 n15 vss ${nmos} ${width}
${prefix}19 vin1 n21 n12 vss ${nmos} ${width}
${prefix}20 n12 n22 n13 vss ${nmos} ${width}
C21 n13 vout1 1p
C22 n12 vss 1p
${prefix}23 vss n8 n21 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n21 vdd ${pmos} ${mir}
${prefix}27 vss n9 n22 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n22 vdd ${pmos} ${mir}
.ends blk_at_2898_clock
