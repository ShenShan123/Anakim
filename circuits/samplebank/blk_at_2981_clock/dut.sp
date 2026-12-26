* Adapted from Analog Circuits SKY130. analogtobi_2981, clock. See docs/blocks.md.
.subckt blk_at_2981_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n12 n13 n16 ${pmos} ${mir}
${prefix}7 n14 vss n13 n16 ${pmos} ${mir}
C8 vout1 n15 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
R13 vdd n10 10k
${prefix}14 n17 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}17 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n18 n11 vss ${nmos} ${width}
${prefix}19 n11 n19 n12 vss ${nmos} ${width}
C20 n12 vout1 1p
C21 n11 vss 1p
${prefix}22 vss n7 n18 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}26 vss n8 n19 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_2981_clock
