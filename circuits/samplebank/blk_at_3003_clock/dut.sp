* Adapted from Analog Circuits SKY130. analogtobi_3003, clock. See docs/blocks.md.
.subckt blk_at_3003_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n11 n12 n15 ${pmos} ${mir}
${prefix}7 n13 vss n12 n15 ${pmos} ${mir}
C8 vout1 n14 1p
${prefix}9 n8 n9 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
R11 vdd n9 10k
${prefix}12 n16 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n17 n10 vss ${nmos} ${width}
${prefix}17 n10 n18 n11 vss ${nmos} ${width}
C18 n11 vout1 1p
C19 n10 vss 1p
${prefix}20 vss n6 n17 vss ${nmos} ${width}
${prefix}21 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n6 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}24 vss n7 n18 vss ${nmos} ${width}
${prefix}25 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n7 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_3003_clock
