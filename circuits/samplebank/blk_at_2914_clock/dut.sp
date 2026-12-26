* Adapted from Analog Circuits SKY130. analogtobi_2914, clock. See docs/blocks.md.
.subckt blk_at_2914_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 n12 n16 ${pmos} ${mir}
${prefix}2 n14 vss n12 n16 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb2 vss vss ${nmos} ${width}
${prefix}13 vb2 vb2 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n19 n12 vss ${nmos} ${width}
${prefix}17 n12 n20 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
${prefix}20 vss n8 n19 vss ${nmos} ${width}
${prefix}21 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n8 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}24 vss n9 n20 vss ${nmos} ${width}
${prefix}25 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n9 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2914_clock
