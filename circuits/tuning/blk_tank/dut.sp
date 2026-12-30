* Adapted from Analog Circuits SKY130. analogtobi_1148, core. See docs/blocks.md.
* Complete both sides of the cross-coupled tank and share the tail resistor.
.subckt blk_tank vcont1 vdd vout1 vout2 vss
L1 vout1 vout2 1u
Rloss vout1 vout2 30k
C2 vout2 vcont1 1p
C3 vout1 vcont1 1p
${prefix}4 vout1 vout2 n5 vss ${nmos} ${width}
R5 n5 vss 2k
${prefix}6 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 vout1 n5 vss ${nmos} ${width}
${prefix}8 vout1 vout2 vdd vdd ${pmos} ${mir}
.ends blk_tank
