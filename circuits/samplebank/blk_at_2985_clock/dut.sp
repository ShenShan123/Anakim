* Adapted from Analog Circuits SKY130. analogtobi_2985, clock. See docs/blocks.md.
.subckt blk_at_2985_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n12 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
R13 vdd n10 10k
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 vin1 n17 n11 vss ${nmos} ${width}
${prefix}16 n11 n18 n12 vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 vss 1p
${prefix}19 vss n7 n17 vss ${nmos} ${width}
${prefix}20 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}23 vss n8 n18 vss ${nmos} ${width}
${prefix}24 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2985_clock
