* Adapted from Analog Circuits SKY130. analogtobi_2895, clock. See docs/blocks.md.
.subckt blk_at_2895_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 n13 n17 ${pmos} ${mir}
${prefix}2 n15 vss n13 n17 ${pmos} ${mir}
${prefix}3 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 n11 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n20 n12 vss vss ${nmos} ${width}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n20 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n12 vss vss ${nmos} ${width}
${prefix}15 n10 n12 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n12 vb2 vdd vdd ${pmos} ${mir}
R18 n12 n10 10k
${prefix}19 vin1 n21 n13 vss ${nmos} ${width}
${prefix}20 n13 n22 n14 vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 vss 1p
${prefix}23 vss n8 n21 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n21 vdd ${pmos} ${mir}
${prefix}27 vss n9 n22 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n22 vdd ${pmos} ${mir}
.ends blk_at_2895_clock
