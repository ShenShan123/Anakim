* Adapted from Analog Circuits SKY130. analogtobi_3426, clock. See docs/blocks.md.
.subckt blk_at_3426_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n9 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n21 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n21 vdd vdd ${pmos} ${mir}
${prefix}13 n21 n21 vdd vdd ${pmos} ${mir}
R14 n10 n20 10k
R15 vdd n20 10k
R16 vdd n10 10k
${prefix}17 n20 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 vin1 n22 n17 vss ${nmos} ${width}
${prefix}20 n18 n23 n19 vss ${nmos} ${width}
${prefix}21 n18 n22 vss vss ${nmos} ${width}
${prefix}22 n17 n23 vss vss ${nmos} ${width}
C23 n19 vout1 1p
C24 n18 n17 1p
${prefix}25 vss n7 n22 vss ${nmos} ${width}
${prefix}26 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk1 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n22 vdd ${pmos} ${mir}
${prefix}29 vss n8 n23 vss ${nmos} ${width}
${prefix}30 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}31 n8 vclk2 vss vss ${nmos} ${width}
${prefix}32 vdd n8 n23 vdd ${pmos} ${mir}
.ends blk_at_3426_clock
