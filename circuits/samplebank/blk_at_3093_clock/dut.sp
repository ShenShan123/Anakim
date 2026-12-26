* Adapted from Analog Circuits SKY130. analogtobi_3093, clock. See docs/blocks.md.
.subckt blk_at_3093_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n17 n16 n15 vss ${nmos} ${width}
${prefix}3 n15 vb1 vss vss ${nmos} ${width}
${prefix}4 n17 n13 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n10 vdd ${pmos} ${mir}
${prefix}6 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n17 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n14 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
R11 n12 vss 10k
R12 vdd n14 10k
${prefix}13 n14 n14 n12 vss ${nmos} ${width}
${prefix}14 vin1 n18 n15 vss ${nmos} ${width}
${prefix}15 n15 n19 n16 vss ${nmos} ${width}
C16 n16 vout1 1p
C17 n15 vss 1p
${prefix}18 vss n8 n18 vss ${nmos} ${width}
${prefix}19 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n8 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}22 vss n9 n19 vss ${nmos} ${width}
${prefix}23 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n9 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3093_clock
