{
  programs.micro = {
    enable = true;
    settings = {
      # Основные настройки подсветки
      syntax = true;
      colorscheme = "solarized";
      
      # Дополнительные настройки внешнего вида
      autosyntax = true;    # Автоматическое определение синтаксиса
      diffgutter = true;    # Показывать изменения в гите
      hlsearch = true;      # Подсветка поиска
      hlline = true;        # Подсветка текущей строки
      
      # Цвета интерфейса
      colorcolumn = 80;     # Вертикальная линия на 80 символов
      statusline = true;    # Строка статуса
      scrollbar = true;     # Полоса прокрутки
    };
    
    # Плагины для улучшения подсветки
#    plugins = [
#      "comment"    # Умное комментирование
#      "linter"     # Проверка синтаксиса
#    ];
  };
}
