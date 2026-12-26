* Adapted from Analog Circuits SKY130. analogtobi_3392, clock. See docs/blocks.md.
.subckt blk_at_3392_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n12 n20 n14 vss ${nmos} ${width}
${prefix}3 n14 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n15 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n17 vdd ${pmos} ${mir}
${prefix}6 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n11 vdd vdd ${pmos} ${mir}
R12 vb2 vss 10k
${prefix}13 n11 n13 vb2 vss ${nmos} ${width}
${prefix}14 n13 vb2 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n11 vdd vdd ${pmos} ${mir}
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
.ends blk_at_3392_clock
