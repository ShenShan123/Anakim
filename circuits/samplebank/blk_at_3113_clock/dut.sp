* Adapted from Analog Circuits SKY130. analogtobi_3113, clock. See docs/blocks.md.
.subckt blk_at_3113_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n13 n11 vss ${nmos} ${width}
${prefix}2 vout1 n13 n12 vss ${nmos} ${width}
${prefix}3 n12 n17 vss vss ${nmos} ${width}
${prefix}4 n11 n17 vss vss ${nmos} ${width}
${prefix}5 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 n16 n19 ${pmos} ${mir}
${prefix}7 n17 vss n16 n19 ${pmos} ${mir}
${prefix}8 n20 n13 vss vss ${nmos} ${width}
${prefix}9 n13 n13 n20 vss ${nmos} ${width}
${prefix}10 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}11 n14 vb3 vb2 vss ${nmos} ${width}
${prefix}12 vb3 vb2 vss vss ${nmos} ${width}
${prefix}13 vb2 n18 vss vss ${nmos} ${width}
${prefix}14 n18 n18 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}17 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n21 n15 vss ${nmos} ${width}
${prefix}19 n15 n22 n16 vss ${nmos} ${width}
C20 n16 vout1 1p
C21 n15 vss 1p
${prefix}22 vss n9 n21 vss ${nmos} ${width}
${prefix}23 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n9 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n9 n21 vdd ${pmos} ${mir}
${prefix}26 vss n10 n22 vss ${nmos} ${width}
${prefix}27 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n10 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n10 n22 vdd ${pmos} ${mir}
.ends blk_at_3113_clock
