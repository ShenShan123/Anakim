* Adapted from Analog Circuits SKY130. analogtobi_3339, clock. See docs/blocks.md.
.subckt blk_at_3339_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n9 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n10 vss vss ${nmos} ${width}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n16 n13 vss ${nmos} ${width}
${prefix}15 n14 n17 n15 vss ${nmos} ${width}
${prefix}16 n14 n16 vss vss ${nmos} ${width}
${prefix}17 n13 n17 vss vss ${nmos} ${width}
C18 n15 vout1 1p
C19 n14 n13 1p
${prefix}20 vss n7 n16 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}24 vss n8 n17 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_3339_clock
