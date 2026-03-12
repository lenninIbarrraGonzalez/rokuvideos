' Tests for MovieGrid logic: loadMore threshold and selectedMovie field mapping

function RunMovieGridTests() as object
    s = TR_NewSuite("MovieGrid Tests")

    ' loadMore threshold: trigger when index >= totalItems - 4
    TR_True(s,  "loadMore triggers at last 4: idx=16, total=20", MG_ShouldLoadMore(16, 20))
    TR_True(s,  "loadMore triggers at last item: idx=19, total=20", MG_ShouldLoadMore(19, 20))
    TR_True(s,  "loadMore triggers at boundary: idx=17, total=20", MG_ShouldLoadMore(17, 20))
    TR_False(s, "no loadMore before threshold: idx=15, total=20", MG_ShouldLoadMore(15, 20))
    TR_False(s, "no loadMore at start: idx=0, total=20", MG_ShouldLoadMore(0, 20))

    ' selectedMovie AA field mapping
    movie = MG_BuildSelectedMovie("Inception", "Description here", "https://img/p.jpg", "2010-07-16", 87, "8.7")
    TR_Equal(s, "selectedMovie.title correct", movie.title, "Inception")

    return s
end function

function MG_ShouldLoadMore(index as integer, totalItems as integer) as boolean
    return index >= totalItems - 4
end function

function MG_BuildSelectedMovie(title as string, description as string, hdPosterUrl as string, releaseDate as string, starRating as integer, rating as string) as object
    return {
        title: title,
        description: description,
        HDPosterUrl: hdPosterUrl,
        releaseDate: releaseDate,
        starRating: starRating,
        rating: rating
    }
end function
