* Adapted from Analog Circuits SKY130. analogtobi_1992, core. See docs/blocks.md.
.subckt blk_at_1992 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n9 n12 ${pmos} ${mir}
${prefix}2 n10 vin1 n9 n12 ${pmos} ${mir}
${prefix}3 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n7 n8 vss vss ${nmos} ${width}
${prefix}10 vb1 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n7 n7 vdd vdd ${pmos} ${mir}
R12 n6 vss 10k
R13 vdd n8 10k
${prefix}14 n8 n8 n6 vss ${nmos} ${width}
.ends blk_at_1992
