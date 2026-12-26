* Adapted from Analog Circuits SKY130. analogtobi_3360, clock. See docs/blocks.md.
.subckt blk_at_3360_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n10 n17 n11 vss ${nmos} ${width}
${prefix}3 n11 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 n8 n9 vdd vdd ${pmos} ${mir}
R10 vdd n18 10k
R11 n9 vss 10k
${prefix}12 n9 n9 n18 vdd ${pmos} ${mir}
${prefix}13 vin1 n19 n15 vss ${nmos} ${width}
${prefix}14 n16 n20 n17 vss ${nmos} ${width}
${prefix}15 n16 n19 vss vss ${nmos} ${width}
${prefix}16 n15 n20 vss vss ${nmos} ${width}
C17 n17 vout1 1p
C18 n16 n15 1p
${prefix}19 vss n6 n19 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n19 vdd ${pmos} ${mir}
${prefix}23 vss n7 n20 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n20 vdd ${pmos} ${mir}
.ends blk_at_3360_clock
