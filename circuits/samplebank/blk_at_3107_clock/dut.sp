* Adapted from Analog Circuits SKY130. analogtobi_3107, clock. See docs/blocks.md.
.subckt blk_at_3107_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n11 n9 vss ${nmos} ${width}
${prefix}2 vout1 n11 n10 vss ${nmos} ${width}
${prefix}3 n10 n15 vss vss ${nmos} ${width}
${prefix}4 n9 n15 vss vss ${nmos} ${width}
${prefix}5 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n14 n14 n16 ${pmos} ${mir}
${prefix}7 n15 vss n14 n16 ${pmos} ${mir}
${prefix}8 n17 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 n17 vss ${nmos} ${width}
${prefix}10 n11 n12 vdd vdd ${pmos} ${mir}
R11 n12 vss 10k
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vin1 n18 n13 vss ${nmos} ${width}
${prefix}14 n13 n19 n14 vss ${nmos} ${width}
C15 n14 vout1 1p
C16 n13 vss 1p
${prefix}17 vss n7 n18 vss ${nmos} ${width}
${prefix}18 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n7 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}21 vss n8 n19 vss ${nmos} ${width}
${prefix}22 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3107_clock
