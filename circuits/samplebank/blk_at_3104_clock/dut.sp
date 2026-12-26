* Adapted from Analog Circuits SKY130. analogtobi_3104, clock. See docs/blocks.md.
.subckt blk_at_3104_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n16 n15 n14 vss ${nmos} ${width}
${prefix}3 n14 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n12 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n13 vss vss ${nmos} ${width}
${prefix}9 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 n17 vdd ${pmos} ${mir}
R11 n11 vss 10k
R12 vdd n13 10k
${prefix}13 n13 n13 n11 vss ${nmos} ${width}
${prefix}14 vin1 n18 n14 vss ${nmos} ${width}
${prefix}15 n14 n19 n15 vss ${nmos} ${width}
C16 n15 vout1 1p
C17 n14 vss 1p
${prefix}18 vss n7 n18 vss ${nmos} ${width}
${prefix}19 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n7 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}22 vss n8 n19 vss ${nmos} ${width}
${prefix}23 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3104_clock
