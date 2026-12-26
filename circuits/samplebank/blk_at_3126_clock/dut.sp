* Adapted from Analog Circuits SKY130. analogtobi_3126, clock. See docs/blocks.md.
.subckt blk_at_3126_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n17 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n17 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}5 n18 n18 vss vss ${nmos} ${width}
${prefix}6 n16 vss n15 vss ${nmos} ${width}
${prefix}7 n14 n14 n15 vss ${nmos} ${width}
${prefix}8 n15 n11 vss vss ${nmos} ${width}
${prefix}9 vout1 n18 vss vss ${nmos} ${width}
${prefix}10 n11 n11 vss vss ${nmos} ${width}
${prefix}11 vb1 n12 vss vss ${nmos} ${width}
${prefix}12 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n12 vss vss ${nmos} ${width}
${prefix}15 n10 n12 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n12 vb2 vdd vdd ${pmos} ${mir}
R18 n12 n10 10k
${prefix}19 vin1 n19 n13 vss ${nmos} ${width}
${prefix}20 n13 n20 n14 vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 vss 1p
${prefix}23 vss n8 n19 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}27 vss n9 n20 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_3126_clock
