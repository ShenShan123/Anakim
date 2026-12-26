* Adapted from Analog Circuits SKY130. analogtobi_2903, clock. See docs/blocks.md.
.subckt blk_at_2903_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 n10 n14 ${pmos} ${mir}
${prefix}2 n12 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n9 10k
${prefix}11 n17 n9 vss vss ${nmos} ${width}
${prefix}12 n9 n9 vss vss ${nmos} ${width}
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n17 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n18 n10 vss ${nmos} ${width}
${prefix}16 n10 n19 n11 vss ${nmos} ${width}
C17 n11 vout1 1p
C18 n10 vss 1p
${prefix}19 vss n6 n18 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}23 vss n7 n19 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_2903_clock
