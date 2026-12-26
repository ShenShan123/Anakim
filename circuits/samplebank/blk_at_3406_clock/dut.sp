* Adapted from Analog Circuits SKY130. analogtobi_3406, clock. See docs/blocks.md.
.subckt blk_at_3406_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
${prefix}13 n20 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n20 n20 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n20 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n21 n17 vss ${nmos} ${width}
${prefix}18 n18 n22 n19 vss ${nmos} ${width}
${prefix}19 n18 n21 vss vss ${nmos} ${width}
${prefix}20 n17 n22 vss vss ${nmos} ${width}
C21 n19 vout1 1p
C22 n18 n17 1p
${prefix}23 vss n7 n21 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n21 vdd ${pmos} ${mir}
${prefix}27 vss n8 n22 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n22 vdd ${pmos} ${mir}
.ends blk_at_3406_clock
