* Adapted from Analog Circuits SKY130. analogtobi_3327, clock. See docs/blocks.md.
.subckt blk_at_3327_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n9 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
${prefix}7 n9 n11 vss vss ${nmos} ${width}
${prefix}8 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
R10 n8 vss 10k
R11 vdd n11 10k
${prefix}12 n11 n11 n8 vss ${nmos} ${width}
${prefix}13 vin1 n16 n13 vss ${nmos} ${width}
${prefix}14 n14 n17 n15 vss ${nmos} ${width}
${prefix}15 n14 n16 vss vss ${nmos} ${width}
${prefix}16 n13 n17 vss vss ${nmos} ${width}
C17 n15 vout1 1p
C18 n14 n13 1p
${prefix}19 vss n6 n16 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}23 vss n7 n17 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_3327_clock
