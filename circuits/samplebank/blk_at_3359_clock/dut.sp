* Adapted from Analog Circuits SKY130. analogtobi_3359, clock. See docs/blocks.md.
.subckt blk_at_3359_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n10 n17 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 n8 n9 vdd vdd ${pmos} ${mir}
R10 n9 vss 10k
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vin1 n18 n15 vss ${nmos} ${width}
${prefix}13 n16 n19 n17 vss ${nmos} ${width}
${prefix}14 n16 n18 vss vss ${nmos} ${width}
${prefix}15 n15 n19 vss vss ${nmos} ${width}
C16 n17 vout1 1p
C17 n16 n15 1p
${prefix}18 vss n6 n18 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}22 vss n7 n19 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_3359_clock
