* Adapted from Analog Circuits SKY130. analogtobi_3116, clock. See docs/blocks.md.
.subckt blk_at_3116_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n15 vss vss ${nmos} ${width}
${prefix}6 n13 vss n12 vss ${nmos} ${width}
${prefix}7 n11 n11 n12 vss ${nmos} ${width}
${prefix}8 n12 n8 vss vss ${nmos} ${width}
${prefix}9 vout1 n15 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 n9 vss 10k
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n16 n10 vss ${nmos} ${width}
${prefix}15 n10 n17 n11 vss ${nmos} ${width}
C16 n11 vout1 1p
C17 n10 vss 1p
${prefix}18 vss n6 n16 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}22 vss n7 n17 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_3116_clock
