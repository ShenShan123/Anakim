* Adapted from Analog Circuits SKY130. analogtobi_2658, clock. See docs/blocks.md.
.subckt blk_at_2658_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n18 vss ${nmos} ${width}
${prefix}4 vout1 n12 n16 vss ${nmos} ${width}
${prefix}5 n19 vss n11 vss ${nmos} ${width}
${prefix}6 n17 n15 n11 vss ${nmos} ${width}
${prefix}7 n11 vb2 vss vss ${nmos} ${width}
${prefix}8 n15 vb3 n17 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n20 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n20 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 n13 vss 10k
${prefix}16 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n21 n14 vss ${nmos} ${width}
${prefix}18 n14 n22 n15 vss ${nmos} ${width}
C19 n15 vout1 1p
C20 n14 vss 1p
${prefix}21 vss n9 n21 vss ${nmos} ${width}
${prefix}22 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n21 vdd ${pmos} ${mir}
${prefix}25 vss n10 n22 vss ${nmos} ${width}
${prefix}26 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n10 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n10 n22 vdd ${pmos} ${mir}
.ends blk_at_2658_clock
