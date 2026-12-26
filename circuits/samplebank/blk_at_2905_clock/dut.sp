* Adapted from Analog Circuits SKY130. analogtobi_2905, clock. See docs/blocks.md.
.subckt blk_at_2905_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 n11 n15 ${pmos} ${mir}
${prefix}2 n13 vss n11 n15 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n18 n11 vss ${nmos} ${width}
${prefix}15 n11 n19 n12 vss ${nmos} ${width}
C16 n12 vout1 1p
C17 n11 vss 1p
${prefix}18 vss n7 n18 vss ${nmos} ${width}
${prefix}19 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n7 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}22 vss n8 n19 vss ${nmos} ${width}
${prefix}23 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_2905_clock
