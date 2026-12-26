* Adapted from Analog Circuits SKY130. analogtobi_3213, clock. See docs/blocks.md.
.subckt blk_at_3213_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 vout1 n18 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n12 n17 n13 vss ${nmos} ${width}
${prefix}5 n13 n10 vss vss ${nmos} ${width}
${prefix}6 n18 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb1 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n11 vdd vdd ${pmos} ${mir}
R16 vb1 n9 10k
${prefix}17 vin1 n19 n15 vss ${nmos} ${width}
${prefix}18 n16 n20 n17 vss ${nmos} ${width}
${prefix}19 n16 n19 vss vss ${nmos} ${width}
${prefix}20 n15 n20 vss vss ${nmos} ${width}
C21 n17 vout1 1p
C22 n16 n15 1p
${prefix}23 vss n7 n19 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}27 vss n8 n20 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3213_clock
