* Adapted from Analog Circuits SKY130. analogtobi_2685, clock. See docs/blocks.md.
.subckt blk_at_2685_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n10 n11 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 n9 vss 10k
${prefix}13 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n15 n10 vss ${nmos} ${width}
${prefix}15 n10 n16 n11 vss ${nmos} ${width}
C16 n11 vout1 1p
C17 n10 vss 1p
${prefix}18 vss n6 n15 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n15 vdd ${pmos} ${mir}
${prefix}22 vss n7 n16 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n16 vdd ${pmos} ${mir}
.ends blk_at_2685_clock
