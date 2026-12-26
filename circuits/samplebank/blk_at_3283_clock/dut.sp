* Adapted from Analog Circuits SKY130. analogtobi_3283, clock. See docs/blocks.md.
.subckt blk_at_3283_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n17 n12 n16 ${pmos} ${mir}
${prefix}4 n13 vss n12 n16 ${pmos} ${mir}
${prefix}5 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n18 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n10 n11 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n11 vss vss ${nmos} ${width}
${prefix}13 n9 n11 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb1 vdd vdd ${pmos} ${mir}
R16 n11 n9 10k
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
.ends blk_at_3283_clock
