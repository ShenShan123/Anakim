* Adapted from Analog Circuits SKY130. analogtobi_3206, clock. See docs/blocks.md.
.subckt blk_at_3206_clock vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n20 n17 n13 n16 ${pmos} ${mir}
${prefix}2 n21 vss n13 n16 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n19 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}6 n19 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n21 vb2 vss vss ${nmos} ${width}
${prefix}9 n20 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n11 n21 vss ${nmos} ${width}
${prefix}11 vout1 n11 n20 vss ${nmos} ${width}
${prefix}12 n23 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n23 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vdd n22 10k
R16 n12 vss 10k
${prefix}17 n12 n12 n22 vdd ${pmos} ${mir}
${prefix}18 vin1 n24 n15 vss ${nmos} ${width}
${prefix}19 n16 n25 n17 vss ${nmos} ${width}
${prefix}20 n16 n24 vss vss ${nmos} ${width}
${prefix}21 n15 n25 vss vss ${nmos} ${width}
C22 n17 vout1 1p
C23 n16 n15 1p
${prefix}24 vss n9 n24 vss ${nmos} ${width}
${prefix}25 n9 vclk1 vdd vdd ${pmos} ${mir}
${prefix}26 n9 vclk1 vss vss ${nmos} ${width}
${prefix}27 vdd n9 n24 vdd ${pmos} ${mir}
${prefix}28 vss n10 n25 vss ${nmos} ${width}
${prefix}29 n10 vclk2 vdd vdd ${pmos} ${mir}
${prefix}30 n10 vclk2 vss vss ${nmos} ${width}
${prefix}31 vdd n10 n25 vdd ${pmos} ${mir}
.ends blk_at_3206_clock
