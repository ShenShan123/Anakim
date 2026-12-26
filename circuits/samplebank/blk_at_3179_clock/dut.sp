* Adapted from Analog Circuits SKY130. analogtobi_3179, clock. See docs/blocks.md.
.subckt blk_at_3179_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n19 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n19 vss ${nmos} ${width}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n20 vss n10 vss ${nmos} ${width}
${prefix}6 n18 n17 n10 vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 n14 vb2 n18 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n20 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vdd n21 10k
R16 n13 vss 10k
${prefix}17 n13 n13 n21 vdd ${pmos} ${mir}
${prefix}18 vin1 n22 n15 vss ${nmos} ${width}
${prefix}19 n16 n23 n17 vss ${nmos} ${width}
${prefix}20 n16 n22 vss vss ${nmos} ${width}
${prefix}21 n15 n23 vss vss ${nmos} ${width}
C22 n17 vout1 1p
C23 n16 n15 1p
${prefix}24 vss n8 n22 vss ${nmos} ${width}
${prefix}25 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n22 vdd ${pmos} ${mir}
${prefix}28 vss n9 n23 vss ${nmos} ${width}
${prefix}29 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n9 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n9 n23 vdd ${pmos} ${mir}
.ends blk_at_3179_clock
