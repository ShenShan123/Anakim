* Adapted from Analog Circuits SKY130. analogtobi_3407, clock. See docs/blocks.md.
.subckt blk_at_3407_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n20 n12 n15 ${pmos} ${mir}
${prefix}2 n13 vss n12 n15 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 vss vss ${nmos} ${width}
${prefix}13 n9 n11 vss vss ${nmos} ${width}
${prefix}14 n11 n9 vdd vdd ${pmos} ${mir}
R15 vdd n11 10k
R16 vdd n9 10k
${prefix}17 vin1 n21 n18 vss ${nmos} ${width}
${prefix}18 n19 n22 n20 vss ${nmos} ${width}
${prefix}19 n19 n21 vss vss ${nmos} ${width}
${prefix}20 n18 n22 vss vss ${nmos} ${width}
C21 n20 vout1 1p
C22 n19 n18 1p
${prefix}23 vss n7 n21 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n21 vdd ${pmos} ${mir}
${prefix}27 vss n8 n22 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n22 vdd ${pmos} ${mir}
.ends blk_at_3407_clock
