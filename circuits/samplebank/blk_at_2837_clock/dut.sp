* Adapted from Analog Circuits SKY130. analogtobi_2837, clock. See docs/blocks.md.
.subckt blk_at_2837_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n15 n16 vdd ${pmos} ${mir}
${prefix}5 vout1 n15 n17 vdd ${pmos} ${mir}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n10 vdd vdd ${pmos} ${mir}
R12 n14 vss 10k
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n10 vb1 n14 vss ${nmos} ${width}
${prefix}15 vin1 n18 n11 vss ${nmos} ${width}
${prefix}16 n11 n19 n12 vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 vss 1p
${prefix}19 vss n7 n18 vss ${nmos} ${width}
${prefix}20 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}23 vss n8 n19 vss ${nmos} ${width}
${prefix}24 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_2837_clock
