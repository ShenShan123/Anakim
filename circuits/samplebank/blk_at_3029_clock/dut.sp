* Adapted from Analog Circuits SKY130. analogtobi_3029, clock. See docs/blocks.md.
.subckt blk_at_3029_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n14 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vss n15 n18 ${pmos} ${mir}
C8 vout1 n17 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n11 n19 vss vss ${nmos} ${width}
${prefix}11 n19 n19 vss vss ${nmos} ${width}
${prefix}12 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb2 vss vss ${nmos} ${width}
${prefix}16 n10 vb2 vss vss ${nmos} ${width}
${prefix}17 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n12 vdd vdd ${pmos} ${mir}
R19 vb2 n10 10k
${prefix}20 vin1 n20 n13 vss ${nmos} ${width}
${prefix}21 n13 n21 n14 vss ${nmos} ${width}
C22 n14 vout1 1p
C23 n13 vss 1p
${prefix}24 vss n8 n20 vss ${nmos} ${width}
${prefix}25 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n20 vdd ${pmos} ${mir}
${prefix}28 vss n9 n21 vss ${nmos} ${width}
${prefix}29 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n9 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n9 n21 vdd ${pmos} ${mir}
.ends blk_at_3029_clock
