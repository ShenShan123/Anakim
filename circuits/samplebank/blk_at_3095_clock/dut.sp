* Adapted from Analog Circuits SKY130. analogtobi_3095, clock. See docs/blocks.md.
.subckt blk_at_3095_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n16 n15 n14 vss ${nmos} ${width}
${prefix}3 n14 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n12 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n13 vss vss ${nmos} ${width}
${prefix}9 n17 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 n17 vdd ${pmos} ${mir}
${prefix}11 n13 n13 vss vss ${nmos} ${width}
${prefix}12 n11 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n11 vdd vdd ${pmos} ${mir}
R14 vdd n13 10k
R15 vdd n11 10k
${prefix}16 vin1 n18 n14 vss ${nmos} ${width}
${prefix}17 n14 n19 n15 vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 vss 1p
${prefix}20 vss n7 n18 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}24 vss n8 n19 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3095_clock
