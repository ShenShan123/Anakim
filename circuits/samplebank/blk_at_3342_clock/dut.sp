* Adapted from Analog Circuits SKY130. analogtobi_3342, clock. See docs/blocks.md.
.subckt blk_at_3342_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n8 n14 n11 vss ${nmos} ${width}
${prefix}3 n11 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
R10 vdd n15 10k
R11 n10 vss 10k
${prefix}12 n10 n10 n15 vdd ${pmos} ${mir}
${prefix}13 vin1 n16 n12 vss ${nmos} ${width}
${prefix}14 n13 n17 n14 vss ${nmos} ${width}
${prefix}15 n13 n16 vss vss ${nmos} ${width}
${prefix}16 n12 n17 vss vss ${nmos} ${width}
C17 n14 vout1 1p
C18 n13 n12 1p
${prefix}19 vss n6 n16 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}23 vss n7 n17 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_3342_clock
