* Adapted from Analog Circuits SKY130. analogtobi_3357, clock. See docs/blocks.md.
.subckt blk_at_3357_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n11 n18 n12 vss ${nmos} ${width}
${prefix}3 n12 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n19 n16 vss ${nmos} ${width}
${prefix}15 n17 n20 n18 vss ${nmos} ${width}
${prefix}16 n17 n19 vss vss ${nmos} ${width}
${prefix}17 n16 n20 vss vss ${nmos} ${width}
C18 n18 vout1 1p
C19 n17 n16 1p
${prefix}20 vss n7 n19 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}24 vss n8 n20 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3357_clock
