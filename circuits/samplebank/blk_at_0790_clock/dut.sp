* Adapted from Analog Circuits SKY130. analogtobi_0790, clock. See docs/blocks.md.
.subckt blk_at_0790_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n21 n14 vss ${nmos} ${width}
${prefix}2 vin1 n20 n12 vss ${nmos} ${width}
${prefix}3 n13 n20 vss vss ${nmos} ${width}
${prefix}4 n12 n21 vss vss ${nmos} ${width}
${prefix}5 n16 n14 ib1 vss ${nmos} ${width}
${prefix}6 n17 vss ib1 vss ${nmos} ${width}
${prefix}7 vout1 vb2 n19 vss ${nmos} ${width}
${prefix}8 n15 vb2 n18 vss ${nmos} ${width}
${prefix}9 n19 n15 vss vss ${nmos} ${width}
${prefix}10 n18 n15 vss vss ${nmos} ${width}
C11 n14 vout1 1p
C12 n13 n12 1p
${prefix}13 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}16 n15 vb1 n17 vdd ${pmos} ${mir}
${prefix}17 vss n10 n20 vss ${nmos} ${width}
${prefix}18 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n10 n20 vdd ${pmos} ${mir}
${prefix}21 vss n11 n21 vss ${nmos} ${width}
${prefix}22 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n11 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n11 n21 vdd ${pmos} ${mir}
.ends blk_at_0790_clock
