* Adapted from Analog Circuits SKY130. analogtobi_2758, clock. See docs/blocks.md.
.subckt blk_at_2758_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 n12 n15 ${pmos} ${mir}
${prefix}4 n13 vss n12 n15 ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n14 n13 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n13 n13 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
R12 vdd n9 10k
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 vin1 n17 n10 vss ${nmos} ${width}
${prefix}15 n10 n18 n11 vss ${nmos} ${width}
C16 n11 vout1 1p
C17 n10 vss 1p
${prefix}18 vss n6 n17 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}22 vss n7 n18 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_2758_clock
