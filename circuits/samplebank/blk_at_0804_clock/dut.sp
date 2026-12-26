* Adapted from Analog Circuits SKY130. analogtobi_0804, clock. See docs/blocks.md.
.subckt blk_at_0804_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n22 n14 vss ${nmos} ${width}
${prefix}2 n15 n23 n13 vss ${nmos} ${width}
${prefix}3 n21 n22 vout1 vss ${nmos} ${width}
${prefix}4 vin1 n23 n12 vss ${nmos} ${width}
${prefix}5 n17 n14 ib1 vss ${nmos} ${width}
${prefix}6 n18 vss ib1 vss ${nmos} ${width}
${prefix}7 n21 vb2 n19 vss ${nmos} ${width}
${prefix}8 n16 vb2 n20 vss ${nmos} ${width}
${prefix}9 n12 n22 vss vss ${nmos} ${width}
${prefix}10 n19 n16 vss vss ${nmos} ${width}
${prefix}11 n20 n16 vss vss ${nmos} ${width}
${prefix}12 n13 n22 vss vss ${nmos} ${width}
${prefix}13 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}14 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}15 n21 vb1 n17 vdd ${pmos} ${mir}
${prefix}16 n16 vb1 n18 vdd ${pmos} ${mir}
C17 n21 n15 1p
C18 n14 n13 1p
C19 n13 n12 1p
C20 n14 n21 1p
${prefix}21 vss n10 n22 vss ${nmos} ${width}
${prefix}22 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n10 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n10 n22 vdd ${pmos} ${mir}
${prefix}25 vss n11 n23 vss ${nmos} ${width}
${prefix}26 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n11 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n11 n23 vdd ${pmos} ${mir}
.ends blk_at_0804_clock
