* Adapted from Analog Circuits SKY130. analogtobi_3349, clock. See docs/blocks.md.
.subckt blk_at_3349_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n10 n16 n13 vss ${nmos} ${width}
${prefix}3 n13 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n10 n17 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb1 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vss vss ${nmos} ${width}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n12 vdd vdd ${pmos} ${mir}
R16 vb1 n9 10k
${prefix}17 vin1 n18 n14 vss ${nmos} ${width}
${prefix}18 n15 n19 n16 vss ${nmos} ${width}
${prefix}19 n15 n18 vss vss ${nmos} ${width}
${prefix}20 n14 n19 vss vss ${nmos} ${width}
C21 n16 vout1 1p
C22 n15 n14 1p
${prefix}23 vss n7 n18 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}27 vss n8 n19 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3349_clock
