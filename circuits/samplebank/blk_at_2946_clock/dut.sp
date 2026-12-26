* Adapted from Analog Circuits SKY130. analogtobi_2946, clock. See docs/blocks.md.
.subckt blk_at_2946_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n10 vss n16 vss ${nmos} ${width}
${prefix}3 n11 n15 n16 vss ${nmos} ${width}
${prefix}4 n16 n12 vss vss ${nmos} ${width}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
C8 vout1 n10 1p
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 n13 vss vss ${nmos} ${width}
${prefix}11 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
R13 n13 vss 10k
${prefix}14 vb2 n15 n13 vss ${nmos} ${width}
${prefix}15 n15 n13 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n17 n14 vss ${nmos} ${width}
${prefix}19 n14 n18 n15 vss ${nmos} ${width}
C20 n15 vout1 1p
C21 n14 vss 1p
${prefix}22 vss n8 n17 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n17 vdd ${pmos} ${mir}
${prefix}26 vss n9 n18 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n18 vdd ${pmos} ${mir}
.ends blk_at_2946_clock
