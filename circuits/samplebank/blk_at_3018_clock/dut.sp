* Adapted from Analog Circuits SKY130. analogtobi_3018, clock. See docs/blocks.md.
.subckt blk_at_3018_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n15 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n16 n13 n14 n17 ${pmos} ${mir}
${prefix}7 n15 vss n14 n17 ${pmos} ${mir}
C8 vout1 n16 1p
${prefix}9 n10 vb1 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n11 vdd vdd ${pmos} ${mir}
R13 vb2 vss 10k
${prefix}14 n11 n13 vb2 vss ${nmos} ${width}
${prefix}15 n13 vb2 vss vss ${nmos} ${width}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n18 n12 vss ${nmos} ${width}
${prefix}19 n12 n19 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
${prefix}22 vss n8 n18 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}26 vss n9 n19 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3018_clock
