* Adapted from Analog Circuits SKY130. analogtobi_3026, clock. See docs/blocks.md.
.subckt blk_at_3026_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n13 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vss n14 n17 ${pmos} ${mir}
C8 vout1 n16 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n10 n18 vss vss ${nmos} ${width}
${prefix}11 n18 n18 vss vss ${nmos} ${width}
${prefix}12 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}13 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n11 vdd vdd ${pmos} ${mir}
R15 vb2 vss 10k
${prefix}16 n11 n13 vb2 vss ${nmos} ${width}
${prefix}17 n13 vb2 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 n19 n12 vss ${nmos} ${width}
${prefix}21 n12 n20 n13 vss ${nmos} ${width}
C22 n13 vout1 1p
C23 n12 vss 1p
${prefix}24 vss n8 n19 vss ${nmos} ${width}
${prefix}25 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}28 vss n9 n20 vss ${nmos} ${width}
${prefix}29 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n9 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_3026_clock
