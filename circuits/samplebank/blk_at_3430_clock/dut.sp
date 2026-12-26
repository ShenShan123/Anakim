* Adapted from Analog Circuits SKY130. analogtobi_3430, clock. See docs/blocks.md.
.subckt blk_at_3430_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n20 n17 vss ${nmos} ${width}
${prefix}15 n18 n21 n19 vss ${nmos} ${width}
${prefix}16 n18 n20 vss vss ${nmos} ${width}
${prefix}17 n17 n21 vss vss ${nmos} ${width}
C18 n19 vout1 1p
C19 n18 n17 1p
${prefix}20 vss n7 n20 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n20 vdd ${pmos} ${mir}
${prefix}24 vss n8 n21 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n21 vdd ${pmos} ${mir}
.ends blk_at_3430_clock
