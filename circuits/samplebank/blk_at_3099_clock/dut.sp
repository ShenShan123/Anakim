* Adapted from Analog Circuits SKY130. analogtobi_3099, clock. See docs/blocks.md.
.subckt blk_at_3099_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n16 n15 n14 vss ${nmos} ${width}
${prefix}3 n14 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n12 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n10 vdd ${pmos} ${mir}
${prefix}6 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n13 vss vss ${nmos} ${width}
${prefix}9 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 n17 vdd ${pmos} ${mir}
R11 n13 vss 10k
${prefix}12 vb2 n15 n13 vss ${nmos} ${width}
${prefix}13 n15 n13 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n18 n14 vss ${nmos} ${width}
${prefix}17 n14 n19 n15 vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 vss 1p
${prefix}20 vss n8 n18 vss ${nmos} ${width}
${prefix}21 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}24 vss n9 n19 vss ${nmos} ${width}
${prefix}25 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n9 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3099_clock
