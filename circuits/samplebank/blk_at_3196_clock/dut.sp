* Adapted from Analog Circuits SKY130. analogtobi_3196, clock. See docs/blocks.md.
.subckt blk_at_3196_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n17 n13 n16 ${pmos} ${mir}
${prefix}2 n21 vss n13 n16 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb2 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n10 vss vss ${nmos} ${width}
${prefix}9 n20 n10 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 vout1 n11 n20 vss ${nmos} ${width}
${prefix}12 n11 n11 n10 vss ${nmos} ${width}
${prefix}13 n10 n10 vss vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 n12 vss 10k
${prefix}16 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n22 n15 vss ${nmos} ${width}
${prefix}18 n16 n23 n17 vss ${nmos} ${width}
${prefix}19 n16 n22 vss vss ${nmos} ${width}
${prefix}20 n15 n23 vss vss ${nmos} ${width}
C21 n17 vout1 1p
C22 n16 n15 1p
${prefix}23 vss n8 n22 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n22 vdd ${pmos} ${mir}
${prefix}27 vss n9 n23 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n23 vdd ${pmos} ${mir}
.ends blk_at_3196_clock
