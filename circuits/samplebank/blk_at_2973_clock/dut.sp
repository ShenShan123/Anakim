* Adapted from Analog Circuits SKY130. analogtobi_2973, clock. See docs/blocks.md.
.subckt blk_at_2973_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n11 vss n17 vss ${nmos} ${width}
${prefix}3 n12 n16 n17 vss ${nmos} ${width}
${prefix}4 n17 n13 vss vss ${nmos} ${width}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
C8 vout1 n11 1p
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 vb1 n18 vss vss ${nmos} ${width}
${prefix}11 n18 n18 vss vss ${nmos} ${width}
${prefix}12 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n14 vdd vdd ${pmos} ${mir}
R19 vb2 n10 10k
${prefix}20 vin1 n19 n15 vss ${nmos} ${width}
${prefix}21 n15 n20 n16 vss ${nmos} ${width}
C22 n16 vout1 1p
C23 n15 vss 1p
${prefix}24 vss n8 n19 vss ${nmos} ${width}
${prefix}25 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}28 vss n9 n20 vss ${nmos} ${width}
${prefix}29 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n9 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2973_clock
