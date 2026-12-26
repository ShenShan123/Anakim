* Adapted from Analog Circuits SKY130. analogtobi_0800, clock. See docs/blocks.md.
.subckt blk_at_0800_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n21 vss vss ${nmos} ${width}
${prefix}2 n14 n20 vout1 vout1 ${nmos} ${width}
${prefix}3 n16 n21 vout1 vss ${nmos} ${width}
${prefix}4 vin1 n20 n12 vss ${nmos} ${width}
${prefix}5 n15 n16 ib1 vss ${nmos} ${width}
${prefix}6 n17 vss ib1 vss ${nmos} ${width}
${prefix}7 vout1 vb2 n18 vss ${nmos} ${width}
${prefix}8 n13 vb2 n19 vss ${nmos} ${width}
${prefix}9 n12 n21 vss vss ${nmos} ${width}
${prefix}10 n18 n13 vss vss ${nmos} ${width}
${prefix}11 n19 n13 vss vss ${nmos} ${width}
C12 n16 n14 1p
C13 n16 n12 1p
C14 n16 vout1 1p
${prefix}15 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 vout1 vb1 n15 vdd ${pmos} ${mir}
${prefix}18 n13 vb1 n17 vdd ${pmos} ${mir}
${prefix}19 vss n10 n20 vss ${nmos} ${width}
${prefix}20 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n10 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n10 n20 vdd ${pmos} ${mir}
${prefix}23 vss n11 n21 vss ${nmos} ${width}
${prefix}24 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n11 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n11 n21 vdd ${pmos} ${mir}
.ends blk_at_0800_clock
