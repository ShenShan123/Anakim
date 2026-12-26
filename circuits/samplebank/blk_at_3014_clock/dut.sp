* Adapted from Analog Circuits SKY130. analogtobi_3014, clock. See docs/blocks.md.
.subckt blk_at_3014_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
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
${prefix}13 n11 vb2 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n18 n12 vss ${nmos} ${width}
${prefix}18 n12 n19 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
${prefix}21 vss n8 n18 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}25 vss n9 n19 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3014_clock
