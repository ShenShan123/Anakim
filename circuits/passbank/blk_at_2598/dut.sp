* Adapted from Analog Circuits SKY130. analogtobi_2598, core. See docs/blocks.md.
.subckt blk_at_2598 vb1 vb2 vb3 vdd vout1 vref1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n15 n16 vss vss ${nmos} ${width}
${prefix}3 n12 vref1 n11 vss ${nmos} ${width}
${prefix}4 n9 n12 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 vdd n14 10k
R13 n8 vss 10k
${prefix}14 n8 n8 n14 vdd ${pmos} ${mir}
${prefix}15 n13 n15 vout1 vdd ${pmos} ${mir}
${prefix}16 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}17 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 n13 vb3 vss vss ${nmos} ${width}
${prefix}19 n10 vb2 n13 vss ${nmos} ${width}
R20 n12 vss 10k
R21 vout1 n12 10k
C22 n15 vss 1p
C23 n10 vout1 1p
.ends blk_at_2598
