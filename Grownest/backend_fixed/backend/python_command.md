  python -m venv venv \                    #Creer un environnement virtuel.
 
  pip install django  \                    #Installer Django.
 
  pip install djangorestframeworck \       #installer Django REST Framework

 
pip install django-cors-headers

  pip install djoser \                     #bebliotheque djoser

  mkdir projet \                           #cree dossier
 
python -m django startproject backend  \   #Creer le projet dans le dossier actuel.
 
 python manage.py startapp app_name \      #Creer une nouvelle application.
 
 python manage.py makemigrations \         #Preparer les fichiers de migration.
 
 python manage.py migrate \                #Appliquer les migrations a la base de donnees.
 
 python manage.py runserver \              #Lancer le serveur de developpement.
 
 python manage.py createsuperuser \        ####Creer un compte administrateur.
 
 pip freeze > requirements.txtSauvegarder \ ####les bibliotheques installee

python -m pip install --upgrade pip
pip install psycopg2-binary       \         #instalation drive psycopg2 pour relie django-postgreSQL 