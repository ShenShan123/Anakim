* Adapted from Analog Circuits SKY130. analogtobi_3366, clock. See docs/blocks.md.
.subckt blk_at_3366_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n11 n18 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 vb1 n10 vss vss ${nmos} ${width}
${prefix}10 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
${prefix}13 n19 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n19 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n20 n16 vss ${nmos} ${width}
${prefix}18 n17 n21 n18 vss ${nmos} ${width}
${prefix}19 n17 n20 vss vss ${nmos} ${width}
${prefix}20 n16 n21 vss vss ${nmos} ${width}
C21 n18 vout1 1p
C22 n17 n16 1p
${prefix}23 vss n7 n20 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n20 vdd ${pmos} ${mir}
${prefix}27 vss n8 n21 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n21 vdd ${pmos} ${mir}
.ends blk_at_3366_clock
