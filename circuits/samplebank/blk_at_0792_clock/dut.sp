* Adapted from Analog Circuits SKY130. analogtobi_0792, clock. See docs/blocks.md.
.subckt blk_at_0792_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
C1 n14 vin1 1p
C2 n16 n18 1p
C3 n13 n12 1p
C4 n14 vout1 1p
${prefix}5 n18 n23 vout1 vss ${nmos} ${width}
${prefix}6 n14 n22 n16 vss ${nmos} ${width}
${prefix}7 n13 n23 n14 vss ${nmos} ${width}
${prefix}8 vin1 n22 n12 vss ${nmos} ${width}
${prefix}9 n18 n22 vss vss ${nmos} ${width}
${prefix}10 n16 n23 vss vss ${nmos} ${width}
${prefix}11 n13 n22 vss vss ${nmos} ${width}
${prefix}12 n12 n23 vss vss ${nmos} ${width}
${prefix}13 n17 n14 ib1 vss ${nmos} ${width}
${prefix}14 n19 vss ib1 vss ${nmos} ${width}
${prefix}15 vout1 vb2 n20 vss ${nmos} ${width}
${prefix}16 n15 vb2 n21 vss ${nmos} ${width}
${prefix}17 n20 n15 vss vss ${nmos} ${width}
${prefix}18 n21 n15 vss vss ${nmos} ${width}
${prefix}19 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 vb1 n17 vdd ${pmos} ${mir}
${prefix}22 n15 vb1 n19 vdd ${pmos} ${mir}
${prefix}23 vss n10 n22 vss ${nmos} ${width}
${prefix}24 n10 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n10 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n10 n22 vdd ${pmos} ${mir}
${prefix}27 vss n11 n23 vss ${nmos} ${width}
${prefix}28 n11 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n11 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n11 n23 vdd ${pmos} ${mir}
.ends blk_at_0792_clock
