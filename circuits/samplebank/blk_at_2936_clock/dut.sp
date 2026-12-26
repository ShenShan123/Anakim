* Adapted from Analog Circuits SKY130. analogtobi_2936, clock. See docs/blocks.md.
.subckt blk_at_2936_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n9 vss n15 vss ${nmos} ${width}
${prefix}3 n10 n14 n15 vss ${nmos} ${width}
${prefix}4 n15 n11 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n11 n12 vdd vdd ${pmos} ${mir}
R11 vb1 vss 10k
${prefix}12 n12 n14 vb1 vss ${nmos} ${width}
${prefix}13 n14 vb1 vss vss ${nmos} ${width}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n16 n13 vss ${nmos} ${width}
${prefix}17 n13 n17 n14 vss ${nmos} ${width}
C18 n14 vout1 1p
C19 n13 vss 1p
${prefix}20 vss n7 n16 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}24 vss n8 n17 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_2936_clock
