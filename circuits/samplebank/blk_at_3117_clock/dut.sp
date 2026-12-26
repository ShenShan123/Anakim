* Adapted from Analog Circuits SKY130. analogtobi_3117, clock. See docs/blocks.md.
.subckt blk_at_3117_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n16 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n16 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 vdd n15 10k
R13 n9 vss 10k
${prefix}14 n9 n9 n15 vdd ${pmos} ${mir}
${prefix}15 vin1 n17 n10 vss ${nmos} ${width}
${prefix}16 n10 n18 n11 vss ${nmos} ${width}
C17 n11 vout1 1p
C18 n10 vss 1p
${prefix}19 vss n6 n17 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}23 vss n7 n18 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_3117_clock
