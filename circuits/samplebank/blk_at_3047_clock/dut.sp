* Adapted from Analog Circuits SKY130. analogtobi_3047, clock. See docs/blocks.md.
.subckt blk_at_3047_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n13 n13 vss vss ${nmos} ${width}
${prefix}3 vout1 n13 n9 n14 ${pmos} ${mir}
${prefix}4 n13 vss n9 n14 ${pmos} ${mir}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n15 n11 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
R12 vdd n11 10k
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 vin1 n16 n12 vss ${nmos} ${width}
${prefix}15 n12 n17 n13 vss ${nmos} ${width}
C16 n13 vout1 1p
C17 n12 vss 1p
${prefix}18 vss n7 n16 vss ${nmos} ${width}
${prefix}19 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n7 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}22 vss n8 n17 vss ${nmos} ${width}
${prefix}23 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_3047_clock
