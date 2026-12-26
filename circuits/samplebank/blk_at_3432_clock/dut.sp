* Adapted from Analog Circuits SKY130. analogtobi_3432, clock. See docs/blocks.md.
.subckt blk_at_3432_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n18 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vss n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n9 10k
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vin1 n19 n16 vss ${nmos} ${width}
${prefix}13 n17 n20 n18 vss ${nmos} ${width}
${prefix}14 n17 n19 vss vss ${nmos} ${width}
${prefix}15 n16 n20 vss vss ${nmos} ${width}
C16 n18 vout1 1p
C17 n17 n16 1p
${prefix}18 vss n6 n19 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n19 vdd ${pmos} ${mir}
${prefix}22 vss n7 n20 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n20 vdd ${pmos} ${mir}
.ends blk_at_3432_clock
