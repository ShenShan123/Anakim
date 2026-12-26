* Adapted from Analog Circuits SKY130. analogtobi_3386, clock. See docs/blocks.md.
.subckt blk_at_3386_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n11 n18 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n20 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n20 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n20 vdd vdd ${pmos} ${mir}
R14 n10 n19 10k
R15 vdd n19 10k
R16 vdd n10 10k
${prefix}17 n19 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 vin1 n21 n16 vss ${nmos} ${width}
${prefix}20 n17 n22 n18 vss ${nmos} ${width}
${prefix}21 n17 n21 vss vss ${nmos} ${width}
${prefix}22 n16 n22 vss vss ${nmos} ${width}
C23 n18 vout1 1p
C24 n17 n16 1p
${prefix}25 vss n7 n21 vss ${nmos} ${width}
${prefix}26 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk1 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n21 vdd ${pmos} ${mir}
${prefix}29 vss n8 n22 vss ${nmos} ${width}
${prefix}30 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}31 n8 vclk2 vss vss ${nmos} ${width}
${prefix}32 vdd n8 n22 vdd ${pmos} ${mir}
.ends blk_at_3386_clock
