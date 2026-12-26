* Adapted from Analog Circuits SKY130. analogtobi_2815, clock. See docs/blocks.md.
.subckt blk_at_2815_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n10 n14 n15 vss ${nmos} ${width}
${prefix}3 n15 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vss vss ${nmos} ${width}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 vb1 vss vss ${nmos} ${width}
${prefix}11 n9 vb1 vss vss ${nmos} ${width}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n12 vdd vdd ${pmos} ${mir}
R14 vb1 n9 10k
${prefix}15 vin1 n16 n13 vss ${nmos} ${width}
${prefix}16 n13 n17 n14 vss ${nmos} ${width}
C17 n14 vout1 1p
C18 n13 vss 1p
${prefix}19 vss n7 n16 vss ${nmos} ${width}
${prefix}20 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}23 vss n8 n17 vss ${nmos} ${width}
${prefix}24 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_2815_clock
