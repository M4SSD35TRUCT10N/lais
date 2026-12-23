/* Uebungsdatei mit absichtlich fehlerhafter Bereichspruefung. */
int range_valid(unsigned long size, unsigned long offset, unsigned long count)
{
    return offset + count < size;
}
