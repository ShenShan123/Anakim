* Adapted from Analog Circuits SKY130. analogtobi_3108, clock. See docs/blocks.md.
.subckt blk_at_3108_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n11 n9 vss ${nmos} ${width}
${prefix}2 vout1 n11 n10 vss ${nmos} ${width}
${prefix}3 n10 n15 vss vss ${nmos} ${width}
${prefix}4 n9 n15 vss vss ${nmos} ${width}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 n14 n16 ${pmos} ${mir}
${prefix}7 n15 vss n14 n16 ${pmos} ${mir}
${prefix}8 n18 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 n18 vss ${nmos} ${width}
${prefix}10 n11 n12 vdd vdd ${pmos} ${mir}
R11 vdd n17 10k
R12 n12 vss 10k
${prefix}13 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}14 vin1 n19 n13 vss ${nmos} ${width}
${prefix}15 n13 n20 n14 vss ${nmos} ${width}
C16 n14 vout1 1p
C17 n13 vss 1p
${prefix}18 vss n7 n19 vss ${nmos} ${width}
${prefix}19 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n7 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}22 vss n8 n20 vss ${nmos} ${width}
${prefix}23 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3108_clock
