* Adapted from Analog Circuits SKY130. analogtobi_3069, clock. See docs/blocks.md.
.subckt blk_at_3069_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n14 vss vss ${nmos} ${width}
${prefix}3 vout1 n14 n10 n15 ${pmos} ${mir}
${prefix}4 n14 vss n10 n15 ${pmos} ${mir}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n12 vdd vdd ${pmos} ${mir}
R10 vb2 vss 10k
${prefix}11 n12 n14 vb2 vss ${nmos} ${width}
${prefix}12 n14 vb2 vss vss ${nmos} ${width}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n16 n13 vss ${nmos} ${width}
${prefix}16 n13 n17 n14 vss ${nmos} ${width}
C17 n14 vout1 1p
C18 n13 vss 1p
${prefix}19 vss n8 n16 vss ${nmos} ${width}
${prefix}20 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n8 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n8 n16 vdd ${pmos} ${mir}
${prefix}23 vss n9 n17 vss ${nmos} ${width}
${prefix}24 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n9 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n9 n17 vdd ${pmos} ${mir}
.ends blk_at_3069_clock
