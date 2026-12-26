* Adapted from Analog Circuits SKY130. analogtobi_2893, clock. See docs/blocks.md.
.subckt blk_at_2893_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 n12 n16 ${pmos} ${mir}
${prefix}2 n14 vss n12 n16 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n19 n11 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n19 vdd vdd ${pmos} ${mir}
${prefix}13 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 n9 n11 vss vss ${nmos} ${width}
${prefix}16 n11 n9 vdd vdd ${pmos} ${mir}
R17 vdd n11 10k
R18 vdd n9 10k
${prefix}19 vin1 n20 n12 vss ${nmos} ${width}
${prefix}20 n12 n21 n13 vss ${nmos} ${width}
C21 n13 vout1 1p
C22 n12 vss 1p
${prefix}23 vss n7 n20 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n20 vdd ${pmos} ${mir}
${prefix}27 vss n8 n21 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n21 vdd ${pmos} ${mir}
.ends blk_at_2893_clock
