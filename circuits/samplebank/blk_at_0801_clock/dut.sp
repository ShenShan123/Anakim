* Adapted from Analog Circuits SKY130. analogtobi_0801, clock. See docs/blocks.md.
.subckt blk_at_0801_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n21 vout1 vss ${nmos} ${width}
${prefix}2 n16 n20 vss vss ${nmos} ${width}
${prefix}3 n14 n21 vss vss ${nmos} ${width}
${prefix}4 n14 n20 vout1 vout1 ${nmos} ${width}
${prefix}5 vin1 n20 n12 vss ${nmos} ${width}
${prefix}6 n15 vout1 ib1 vss ${nmos} ${width}
${prefix}7 n17 vss ib1 vss ${nmos} ${width}
${prefix}8 vout1 vb2 n18 vss ${nmos} ${width}
${prefix}9 n13 vb2 n19 vss ${nmos} ${width}
${prefix}10 n12 n21 vss vss ${nmos} ${width}
${prefix}11 n18 n13 vss vss ${nmos} ${width}
${prefix}12 n19 n13 vss vss ${nmos} ${width}
C13 n16 vout1 1p
C14 vout1 n14 1p
C15 vout1 n12 1p
${prefix}16 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}19 n13 vb1 n17 vdd ${pmos} ${mir}
${prefix}20 vss n10 n20 vss ${nmos} ${width}
${prefix}21 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n10 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n10 n20 vdd ${pmos} ${mir}
${prefix}24 vss n11 n21 vss ${nmos} ${width}
${prefix}25 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n11 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n11 n21 vdd ${pmos} ${mir}
.ends blk_at_0801_clock
