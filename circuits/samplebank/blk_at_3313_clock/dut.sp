* Adapted from Analog Circuits SKY130. analogtobi_3313, clock. See docs/blocks.md.
.subckt blk_at_3313_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 vb1 n16 n13 vss ${nmos} ${width}
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 vb2 n11 vdd vdd ${pmos} ${mir}
R10 n12 vss 10k
${prefix}11 vb2 vb2 vss vss ${nmos} ${width}
${prefix}12 n11 vb2 n12 vss ${nmos} ${width}
${prefix}13 vin1 n17 n14 vss ${nmos} ${width}
${prefix}14 n15 n18 n16 vss ${nmos} ${width}
${prefix}15 n15 n17 vss vss ${nmos} ${width}
${prefix}16 n14 n18 vss vss ${nmos} ${width}
C17 n16 vout1 1p
C18 n15 n14 1p
${prefix}19 vss n8 n17 vss ${nmos} ${width}
${prefix}20 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n8 n17 vdd ${pmos} ${mir}
${prefix}23 vss n9 n18 vss ${nmos} ${width}
${prefix}24 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n9 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n9 n18 vdd ${pmos} ${mir}
.ends blk_at_3313_clock
