var _s = floor(argument0);
if (_s == 1)
{
    return make_color_rgb(235, 242, 255);
}
if (_s == 2)
{
    return make_color_rgb(60, 235, 255);
}
if (_s == 3)
{
    return make_color_rgb(255, 165, 45);
}
if (_s == 4)
{
    return make_color_rgb(75, 130, 255);
}
if (_s == 5)
{
    return make_color_rgb(215, 70, 245);
}
if (_s == 6)
{
    return make_color_rgb(60, 235, 95);
}
if (_s == 7)
{
    return make_color_rgb(255, 235, 55);
}
if (_s == 8)
{
    return make_color_hsv(floor(current_time / 10) % 255, 220, 255);
}
if (_s == 9)
{
    return make_color_rgb(175, 90, 235);
}
if (_s == 10)
{
    return make_color_rgb(255, 200, 120);
}
return make_color_rgb(255, 55, 55);
