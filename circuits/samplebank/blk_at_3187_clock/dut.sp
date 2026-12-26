* Adapted from Analog Circuits SKY130. analogtobi_3187, clock. See docs/blocks.md.
.subckt blk_at_3187_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n19 vss ${nmos} ${width}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n20 vss n11 vss ${nmos} ${width}
${prefix}6 n18 n17 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n21 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n21 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 n13 vss 10k
${prefix}16 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n22 n15 vss ${nmos} ${width}
${prefix}18 n16 n23 n17 vss ${nmos} ${width}
${prefix}19 n16 n22 vss vss ${nmos} ${width}
${prefix}20 n15 n23 vss vss ${nmos} ${width}
C21 n17 vout1 1p
C22 n16 n15 1p
${prefix}23 vss n9 n22 vss ${nmos} ${width}
${prefix}24 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n9 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n9 n22 vdd ${pmos} ${mir}
${prefix}27 vss n10 n23 vss ${nmos} ${width}
${prefix}28 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n10 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n10 n23 vdd ${pmos} ${mir}
.ends blk_at_3187_clock
