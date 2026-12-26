* Adapted from Analog Circuits SKY130. analogtobi_3389, clock. See docs/blocks.md.
.subckt blk_at_3389_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n13 n20 n14 vss ${nmos} ${width}
${prefix}3 n14 n11 vss vss ${nmos} ${width}
${prefix}4 n13 n15 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n17 vdd ${pmos} ${mir}
${prefix}6 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb2 vss vss ${nmos} ${width}
${prefix}13 n10 vb2 vss vss ${nmos} ${width}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n12 vdd vdd ${pmos} ${mir}
R16 vb2 n10 10k
${prefix}17 vin1 n21 n18 vss ${nmos} ${width}
${prefix}18 n19 n22 n20 vss ${nmos} ${width}
${prefix}19 n19 n21 vss vss ${nmos} ${width}
${prefix}20 n18 n22 vss vss ${nmos} ${width}
C21 n20 vout1 1p
C22 n19 n18 1p
${prefix}23 vss n8 n21 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n21 vdd ${pmos} ${mir}
${prefix}27 vss n9 n22 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n22 vdd ${pmos} ${mir}
.ends blk_at_3389_clock
